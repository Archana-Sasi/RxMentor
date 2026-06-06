import 'package:flutter/material.dart';

import '../models/user_model.dart';
import '../models/user_notification.dart';
import '../services/auth_service.dart';

/// Screen for pharmacists to send notifications to patients
class SendNotificationScreen extends StatefulWidget {
  const SendNotificationScreen({
    super.key,
    this.recipient, // If null, can send to all patients
  });

  final UserModel? recipient;

  static const route = '/send-notification';

  @override
  State<SendNotificationScreen> createState() => _SendNotificationScreenState();
}

class _SendNotificationScreenState extends State<SendNotificationScreen> {
  final _authService = AuthService();
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _messageController = TextEditingController();
  
  NotificationType _selectedType = NotificationType.general;
  bool _sendToAll = false;
  bool _isSending = false;
  
  // Patient selection
  List<UserModel> _patients = [];
  UserModel? _selectedPatient;
  bool _isLoadingPatients = false;

  @override
  void initState() {
    super.initState();
    _sendToAll = widget.recipient == null;
    if (widget.recipient != null) {
      _selectedPatient = widget.recipient;
    } else {
      _loadPatients();
    }
  }

  Future<void> _loadPatients() async {
    setState(() => _isLoadingPatients = true);
    try {
      final allUsers = await _authService.getAllUsers();
      final currentUser = _authService.currentUser;
      
      // Filter for patients only
      final patients = allUsers.where((u) => 
          u.role == 'patient' && u.id != currentUser?.uid
      ).toList();
      
      if (mounted) {
        setState(() {
          _patients = patients;
          _isLoadingPatients = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoadingPatients = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load patients: $e')),
        );
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _sendNotification() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSending = true);

    try {
      if (_sendToAll) {
        final count = await _authService.sendNotificationToAllPatients(
          title: _titleController.text.trim(),
          message: _messageController.text.trim(),
          type: _selectedType,
        );
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Notification sent to $count patients'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        final recipientId = widget.recipient?.id ?? _selectedPatient?.id;
        if (recipientId == null) throw Exception('No recipient selected');

        final success = await _authService.sendNotification(
          recipientId: recipientId,
          title: _titleController.text.trim(),
          message: _messageController.text.trim(),
          type: _selectedType,
        );
        if (!mounted) return;
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Notification sent to ${_selectedPatient?.displayName ?? 'patient'}'),
              backgroundColor: Colors.green,
            ),
          );
        } else {
          throw Exception('Failed to send');
        }
      }
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSending = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to send notification: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Send Notification'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Recipient Selection
              if (widget.recipient != null)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: Colors.blue.shade50,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.person, color: Colors.blue),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.recipient!.displayName,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              Text(
                                widget.recipient!.email,
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        // Send to all toggle
                        SwitchListTile(
                          title: const Text('Send to all patients'),
                          subtitle: Text(_sendToAll 
                              ? 'Broadcasting to everyone' 
                              : 'Select a specific patient'),
                          value: _sendToAll,
                          onChanged: (value) {
                            setState(() {
                              _sendToAll = value;
                              if (value) _selectedPatient = null;
                            });
                          },
                          secondary: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: _sendToAll ? Colors.blue.shade50 : Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(
                              _sendToAll ? Icons.groups : Icons.person,
                              color: _sendToAll ? Colors.blue : Colors.grey,
                            ),
                          ),
                        ),
                        
                        // Patient Dropdown
                        if (!_sendToAll) ...[
                          const Divider(),
                          const SizedBox(height: 8),
                          _isLoadingPatients 
                              ? const CircularProgressIndicator()
                              : DropdownButtonFormField<UserModel>(
                                  value: _selectedPatient,
                                  isExpanded: true,
                                  decoration: InputDecoration(
                                    labelText: 'Select Patient',
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    prefixIcon: const Icon(Icons.search),
                                  ),
                                  items: _patients.map((user) {
                                    return DropdownMenuItem(
                                      value: user,
                                      child: Text(
                                        user.displayName,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    );
                                  }).toList(),
                                  onChanged: (UserModel? value) {
                                    setState(() => _selectedPatient = value);
                                  },
                                  validator: (value) {
                                    if (!_sendToAll && value == null) {
                                      return 'Please select a patient';
                                    }
                                    return null;
                                  },
                                ),
                        ],
                      ],
                    ),
                  ),
                ),
              // Notification Type hidden - defaulting to General
              const SizedBox(height: 16),

              // Title Field
              Text(
                'Title',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _titleController,
                decoration: InputDecoration(
                  hintText: 'Enter notification title',
                  prefixIcon: const Icon(Icons.title),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a title';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Message Field
              Text(
                'Message',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _messageController,
                maxLines: 5,
                decoration: InputDecoration(
                  hintText: 'Enter your message to the patient...',
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a message';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 32),

              // Send Button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: _isSending ? null : _sendNotification,
                  icon: _isSending
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.send),
                  label: Text(_isSending ? 'Sending...' : 'Send Notification'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getTypeLabel(NotificationType type) {
    switch (type) {
      case NotificationType.general:
        return 'General';
      case NotificationType.reminder:
        return 'Reminder';
      case NotificationType.alert:
        return 'Alert';
      case NotificationType.education:
        return 'Educational';
      case NotificationType.takenAlert:
        return 'Taken Alert';
    }
  }

  IconData _getTypeIcon(NotificationType type) {
    switch (type) {
      case NotificationType.general:
        return Icons.message;
      case NotificationType.reminder:
        return Icons.alarm;
      case NotificationType.alert:
        return Icons.warning;
      case NotificationType.education:
        return Icons.school;
      case NotificationType.takenAlert:
        return Icons.check_circle;
    }
  }

  Color _getTypeColor(NotificationType type) {
    switch (type) {
      case NotificationType.general:
        return Colors.blue;
      case NotificationType.reminder:
        return Colors.orange;
      case NotificationType.alert:
        return Colors.red;
      case NotificationType.education:
        return Colors.purple;
      case NotificationType.takenAlert:
        return Colors.green;
    }
  }
}
