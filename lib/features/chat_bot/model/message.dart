// lib/features/chat_bot/model/message.dart
import 'dart:convert';

enum MessageType {
  plainText,
  jobCard,
  resumeUpload,
  resumeUploadRequired,
  error,
  typing,
  uploadPrompt,
  markdown,
}

enum MessageRole { user, assistant }

class JobListing {
  final String? id;
  final String? title;
  final String? companyName;
  final String? location;
  final String? salary;
  final String? type;
  final String? logoUrl;
  final String? source;
  final List<String> highlights;
  final String? applyUrl;

  const JobListing({
    this.id,
    this.title,
    this.companyName,
    this.location,
    this.salary,
    this.type,
    this.logoUrl,
    this.source,
    this.highlights = const [],
    this.applyUrl,
  });

  factory JobListing.fromJson(Map<String, dynamic> json) {
    final hRaw = json['highlights'] ?? json['responsibilities'] ?? [];
    final List<String> highlights = hRaw is List
        ? hRaw.map((e) => e.toString()).toList()
        : <String>[];
    return JobListing(
      id: json['id']?.toString(),
      title: json['title'] ?? json['jobTitle'] ?? json['job_title'],
      companyName: json['companyName'] ?? json['company'] ?? json['company_name'],
      location: json['location'] ?? json['city'],
      salary: json['salary'] ?? json['salaryRange'] ?? json['salary_range'],
      type: json['type'] ?? json['jobType'] ?? json['employment_type'],
      logoUrl: json['logoUrl'] ?? json['logo'] ?? json['company_logo'],
      source: json['source'] ?? 'Naukri.com',
      highlights: highlights.isNotEmpty
          ? highlights
          : ['Design & User Experience', 'Collaboration & Improvement'],
      applyUrl: json['applyUrl'] ?? json['url'] ?? json['apply_url'],
    );
  }
}

class MessageMetadata {
  final bool partial;
  final List<JobListing> jobs;
  final bool hasMore;
  final int total;
  final int currentPage;
  final String? searchQuery;

  const MessageMetadata({
    this.partial = false,
    this.jobs = const [],
    this.hasMore = false,
    this.total = 0,
    this.currentPage = 1,
    this.searchQuery,
  });

  factory MessageMetadata.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const MessageMetadata();
    final rawJobs = json['jobs'];
    final jobs = rawJobs is List
        ? rawJobs
            .map((j) => JobListing.fromJson(j as Map<String, dynamic>))
            .toList()
        : <JobListing>[];
    return MessageMetadata(
      partial: json['partial'] == true,
      jobs: jobs,
      hasMore: json['hasMore'] == true,
      total: (json['total'] as num?)?.toInt() ?? 0,
      currentPage: (json['currentPage'] as num?)?.toInt() ?? 1,
      searchQuery: json['searchQuery']?.toString(),
    );
  }
}

class ChatMessage {
  final String id;
  final String content;
  final MessageRole role;
  final MessageType type;
  final DateTime timestamp;
  final MessageMetadata metadata;

  const ChatMessage({
    required this.id,
    required this.content,
    required this.role,
    required this.type,
    required this.timestamp,
    this.metadata = const MessageMetadata(),
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    final roleStr = json['role']?.toString() ?? 'assistant';
    final role =
        roleStr == 'user' ? MessageRole.user : MessageRole.assistant;

    final typeStr = json['type']?.toString() ?? 'plainText';
    final metadata = MessageMetadata.fromJson(
        json['metadata'] as Map<String, dynamic>?);

    MessageType type;
    if (metadata.jobs.isNotEmpty) {
      type = MessageType.jobCard;
    } else {
      switch (typeStr) {
        case 'jobCard':
          type = MessageType.jobCard;
          break;
        case 'resumeUpload':
          type = MessageType.resumeUpload;
          break;
        case 'resumeUploadRequired':
          type = MessageType.resumeUploadRequired;
          break;
        case 'error':
          type = MessageType.error;
          break;
        case 'typing':
          type = MessageType.typing;
          break;
        case 'uploadPrompt':
          type = MessageType.uploadPrompt;
          break;
        case 'markdown':
          type = MessageType.markdown;
          break;
        default:
          type = MessageType.plainText;
      }
    }

    DateTime ts;
    try {
      ts = DateTime.parse(json['timestamp']?.toString() ?? '');
    } catch (_) {
      ts = DateTime.now();
    }

    return ChatMessage(
      id: json['id']?.toString() ?? DateTime.now().millisecondsSinceEpoch.toString(),
      content: json['content']?.toString() ?? '',
      role: role,
      type: type,
      timestamp: ts,
      metadata: metadata,
    );
  }

  ChatMessage copyWith({
    String? id,
    String? content,
    MessageRole? role,
    MessageType? type,
    DateTime? timestamp,
    MessageMetadata? metadata,
  }) {
    return ChatMessage(
      id: id ?? this.id,
      content: content ?? this.content,
      role: role ?? this.role,
      type: type ?? this.type,
      timestamp: timestamp ?? this.timestamp,
      metadata: metadata ?? this.metadata,
    );
  }

  // Factory for local user message
  factory ChatMessage.user(String text) => ChatMessage(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        content: text,
        role: MessageRole.user,
        type: MessageType.plainText,
        timestamp: DateTime.now(),
      );

  // Factory for typing indicator
  factory ChatMessage.typing() => ChatMessage(
        id: 'typing_indicator',
        content: '',
        role: MessageRole.assistant,
        type: MessageType.typing,
        timestamp: DateTime.now(),
      );

  // Factory for error
  factory ChatMessage.error(String msg) => ChatMessage(
        id: DateTime.now().millisecondsSinceEpoch.toString() + '_err',
        content: msg,
        role: MessageRole.assistant,
        type: MessageType.error,
        timestamp: DateTime.now(),
      );
}
