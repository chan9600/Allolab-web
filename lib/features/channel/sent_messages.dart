import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:savemom/api/requests/channel_api.dart';




// Card component to display a single sent message
class SentMessageCard extends StatelessWidget {
  final SentMessage message;

  const SentMessageCard({Key? key, required this.message}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    message.title.tr,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Text(
                  DateFormat('MMM dd, yyyy • hh:mm a').format(message.createdAt),
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              message.body.tr,
              style: const TextStyle(fontSize: 14),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.person, size: 16, color: Colors.blue),
                const SizedBox(width: 4),
                Text(
                  'To: ${message.to}',
                  style: TextStyle(
                    color: Colors.grey[700],
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// Component to display a list of sent message cards
class SentMessagesComponent extends StatelessWidget {
  final List<SentMessage> messages;
  final bool isLoading;
  final String? error;

  const SentMessagesComponent({
    Key? key, 
    required this.messages,
    this.isLoading = false,
    this.error,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Padding(
        padding: const EdgeInsets.all(16.0),
        child: const Center(child: CircularProgressIndicator()),
      );
    }

    if (error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              error!.tr,
              style: const TextStyle(color: Colors.red),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    if (messages.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.inbox, size: 48, color: Colors.grey),
            const SizedBox(height: 16),
            Text(
              'No messages found'.tr,
              style: TextStyle(color: Colors.grey[600]),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical:  32.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          Divider(color: Colors.grey,),
          SizedBox(height: 16,),

          Text(
            'Recently Sent Messages'.tr,
            style: TextStyle(fontWeight: FontWeight.bold,
            fontSize: 20
            ),
          ),
          ListView.builder(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            itemCount: messages.length,
            itemBuilder: (context, index) {
              return SentMessageCard(message: messages[index]);
            },
          ),
        ],
      ),
    );
  }
}

// FutureBuilder wrapper to fetch and display sent messages
class SentMessagesWithFutureBuilder extends StatelessWidget {
  final String messageType;

  const SentMessagesWithFutureBuilder({
    Key? key,
    required this.messageType,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<SentMessage>>(
      future: ChannelApi.getSentMessages(messageType),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SentMessagesComponent(
            messages: [],
            isLoading: true,
          );
        }

        if (snapshot.hasError) {
          return SentMessagesComponent(
            messages: [],
            error: 'Error loading messages: ${snapshot.error}',
          );
        }

        final messages = snapshot.data ?? [];
        return SentMessagesComponent(messages: messages);
      },
    );
  }
}