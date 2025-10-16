import 'package:flutter/material.dart';
import 'dart:async';
import 'package:dropdown_search/dropdown_search.dart';
import 'package:get/get.dart';
import 'package:savemom/Config/global_config.dart';
import 'package:savemom/api/requests/channel_api.dart';
import 'package:savemom/features/channel/model.dart';
import 'package:savemom/features/channel/push_notification_compose.dart';
import 'package:savemom/features/channel/sent_messages.dart';
import 'package:savemom/features/users/recently_added_users.dart';
import 'package:savemom/model/recent_user.dart';




class PushNotificationCompose extends StatefulWidget {
  final bool all;
  final UserModel? user;

  PushNotificationCompose({this.all = false, this.user});

  @override
  _PushMessageComposeState createState() => _PushMessageComposeState();
}

class _PushMessageComposeState extends State<PushNotificationCompose> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _bodyController = TextEditingController();

  Contact? selectedContact;
  List<Contact> contacts = [];
  bool isLoadingContacts = false;
  bool isLoading = false;
  List<Template> templates = [];
  Template? selectedTemplate;
  Map<String, String> inputValues = {};
  bool sendToAll = false;

  final _formKeyvariable = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    getTemplates();
  }

  void getTemplates() async {
    setState(() {
      isLoading = true;
    });

    try {
      final data = await ChannelApi.getTemplates("pushmessage");

      if (data.success) {
        List<Template> ls = [];
        data.items.forEach((v) {
          final a = Template.fromJson(v);
          ls.add(a);
        });

        setState(() {
          templates = ls;
        });
      }
    } catch (e) {
      // Handle error
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> handleSend() async {
    if (!sendToAll && widget.user == null) {
      _showSnackBar('Please select a user or send to all users.');
      return;
    }

    if (_titleController.text.isEmpty) {
      _showSnackBar('Please enter a title.');
      return;
    }

    if (_bodyController.text.isEmpty) {
      _showSnackBar('Please enter a message.');
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      final data = {
        'to': widget.all ? 'All Users' : widget.user?.id,
        'body': _bodyController.text,
        'title': _titleController.text,
        'selectedTemplate': selectedTemplate?.id,
        'inputs': inputValues
      };

      print(data);

      if(_formKeyvariable.currentState==null || _formKeyvariable.currentState!.validate()){


      final req = await ChannelApi.sendPushMessage(data);

      _showSnackBar(req.detail, isSuccess: req.success);
      

      if (!mounted) return;
      _titleController.clear();
      _bodyController.clear();
      inputValues.clear();

      }


    } catch (e) {
      print(e);
      _showSnackBar('Failed to send message. Please try again.');
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  void _showSnackBar(String message, {bool isSuccess = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message.tr),
        backgroundColor: isSuccess ? Colors.green : Colors.redAccent,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: EdgeInsets.all(10),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      appBar: AppBar(
        title: Text('Compose Push Message'.tr),
        elevation: 0,
        centerTitle: false,
        actions: [


          if (isLoading)
            Center(
              child: Container(
                margin: EdgeInsets.only(right: 16),
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    theme.colorScheme.onPrimary,
                  ),
                ),
              ),
            ),
        ],
      ),
      body: isLoading && templates.isEmpty
          ? Center(child: CircularProgressIndicator())
          : SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // User info card
                    Card(
                      elevation: 2,
                      margin: EdgeInsets.only(bottom: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Recipient'.tr,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 12),
                            Row(
                              children: [
                                renderUserImage(widget.user?.image, 25),
                                SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        widget.user?.name ?? "No User Selected".tr,
                                        style: theme.textTheme.titleSmall,
                                      ),
                                      if (widget.user?.email != null)
                                        Text(
                                          widget.user!.email ?? "Email not provided".tr,
                                          style: theme.textTheme.bodyMedium?.copyWith(
                                            color: Colors.grey.shade700,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                if(widget.all)
                                Row(
                                  children: [
                                    Text(
                                      'All Users'.tr,
                                      style: TextStyle(
                                        color: sendToAll
                                            ? theme.colorScheme.primary
                                            : Colors.grey.shade600,
                                      ),
                                    ),
                                    Switch(
                                      value: sendToAll,
                                      onChanged: (val) {
                                        setState(() {
                                          sendToAll = val;
                                        });
                                      },
                                      activeColor: theme.colorScheme.primary,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Message Content Card
                    Card(
                      elevation: 2,
                      margin: EdgeInsets.only(bottom: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Message Content'.tr,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 16),
                            
                            // Template dropdown
                            DropdownButtonFormField<Template>(
                              value: selectedTemplate,
                              items: templates.map((template) {
                                return DropdownMenuItem(
                                  value: template,
                                  child: Text(template.name.tr),
                                );
                              }).toList(),
                              onChanged: (template) {
                                setState(() {
                                  selectedTemplate = template;
                                  _titleController.text = template?.title ?? '';
                                  _bodyController.text = template?.message ?? '';
                                  inputValues = {};
                                });
                              },
                              decoration: InputDecoration(
                                labelText: 'Select Template'.tr,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                                filled: true,
                                fillColor: Colors.grey.shade50,
                              ),
                            ),
                            
                            SizedBox(height: 16),
                            
                            // Title field
                            TextField(
                              controller: _titleController,
                              decoration: InputDecoration(
                                labelText: 'Title'.tr,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                                filled: true,
                                fillColor: Colors.grey.shade50,
                              ),
                            ),
                            
                            SizedBox(height: 16),
                            
                            // Message body field
                            TextField(
                              controller: _bodyController,
                              maxLines: 5,
                              decoration: InputDecoration(
                                labelText: 'Message'.tr,
                                alignLabelWithHint: true,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                                filled: true,
                                fillColor: Colors.grey.shade50,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Template inputs if any
                    if (selectedTemplate != null && selectedTemplate!.inputs.isNotEmpty)
                      Form(
                        key: _formKeyvariable,
                        child: Card(
                          elevation: 2,
                          margin: EdgeInsets.only(bottom: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Template Variables'.tr,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                SizedBox(height: 16),
                                ...selectedTemplate!.inputs.map((input) {
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 12),
                                    child: TextFormField(
                                      validator: (value) {
                                        if (value == null || value.isEmpty) {
                                        return 'Please enter $input'.tr;
                                      }
                                      return null;
                                      },
                                      onChanged: (value) => inputValues[input] = value,
                                      decoration: InputDecoration(
                                        labelText: input.toString().tr,
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                                        filled: true,
                                        fillColor: Colors.grey.shade50,
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ],
                            ),
                          ),
                        ),
                      ),
                    
                    SizedBox(height: 8),
                    
                    // Send button
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton.icon(
                        onPressed: isLoading ? null : handleSend,
                        icon: Icon(Icons.send),
                        label: Text(
                          'SEND MESSAGE'.tr,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ),

                    SentMessagesWithFutureBuilder(messageType: "pushmessage")
                  ],
                ),
              ),
            ),
    );
  }
}