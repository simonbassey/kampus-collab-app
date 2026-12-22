import 'dart:convert';

enum PostType { text, image, link }

// Content type from API
enum ContentType { Text, Image, Video, Link }

// Post audience type from API
enum PostAudience { Public, Private, FollowersOnly, Restricted }

// Post type from API
enum ApiPostType { Original, Repost, Quote }

class PostModel {
  final String id;
  final String userId;
  final String userName;
  final String userAvatar;
  final String userHandle;
  final String userRole;
  final String? institutionName;
  final String? institutionAcronym;
  final String? institutionLogoUrl;
  String content;
  String audience;
  final List<String> images;
  final DateTime createdAt;
  int likes;
  int comments;
  int shares;
  int quotes;
  final PostType type;
  final String? link;
  final ApiPostType postType;
  final String? parentId;
  final PostModel? parentPost;
  final bool originalPostUnavailable;
  bool isLiked = false;

  PostModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userAvatar,
    required this.userHandle,
    required this.userRole,
    this.institutionName,
    this.institutionAcronym,
    this.institutionLogoUrl,
    required this.content,
    this.audience = 'Public',
    this.images = const [],
    required this.createdAt,
    this.likes = 0,
    this.comments = 0,
    this.shares = 0,
    this.quotes = 0,
    required this.type,
    this.link,
    this.postType = ApiPostType.Original,
    this.parentId,
    this.parentPost,
    this.originalPostUnavailable = false,
  });

  // Convert API JSON response to PostModel - using simplified structure
  // We'll have to fill in missing fields with mock data for UI display
  factory PostModel.fromJson(Map<String, dynamic> json) {
    String enumValue(dynamic value, Map<int, String> names, String fallback) {
      if (value is int) return names[value] ?? fallback;
      if (value is String && value.isNotEmpty) {
        return value[0].toUpperCase() + value.substring(1);
      }
      return fallback;
    }

    // Convert API content type to our app's PostType
    PostType getPostType(dynamic rawContentType) {
      final contentType = enumValue(rawContentType, const {
        1: 'Text',
        2: 'Image',
        3: 'Video',
        4: 'Link',
      }, 'Text');
      switch (contentType) {
        case 'Image':
        case 'Video':
          return PostType.image;
        case 'Link':
          return PostType.link;
        case 'Text':
        default:
          return PostType.text;
      }
    }

    // Handle the case where media URLs could be a string, JSON string, or a list
    List<String> parseMediaUrls(dynamic mediaUrls) {
      if (mediaUrls == null) return [];

      if (mediaUrls is String) {
        // Check if it's a JSON-encoded array string
        if (mediaUrls.trim().startsWith('[')) {
          try {
            // Parse JSON string to list
            final dynamic decoded = jsonDecode(mediaUrls);
            if (decoded is List) {
              return decoded.map((url) => url.toString()).toList();
            }
          } catch (e) {
            print('Error parsing mediaUrls JSON: $e');
          }
        }
        // The post entity stores media URLs as a comma-separated string.
        if (mediaUrls.contains(',')) {
          return mediaUrls
              .split(',')
              .map((url) => url.trim())
              .where((url) => url.isNotEmpty)
              .toList();
        }
        return mediaUrls.isNotEmpty ? [mediaUrls] : [];
      } else if (mediaUrls is List) {
        return mediaUrls.map((url) => url.toString()).toList();
      }

      return [];
    }

    // Generate a random ID if not present
    final id = json['id']?.toString() ?? '';
    final rawPostType = json['postType'];
    final parsedPostType = switch (rawPostType?.toString().toLowerCase()) {
      'repost' || '1' => ApiPostType.Repost,
      'quote' || '2' => ApiPostType.Quote,
      _ => ApiPostType.Original,
    };
    final rawParentPost = json['parentPost'] ?? json['originalPost'];

    // Map API field names to our model field names
    String userId =
        json['creatorId']?.toString() ?? json['userId']?.toString() ?? '';
    final userName = (json['creatorName'] ?? json['userName'] ?? '').toString();
    final userAvatar =
        (json['creatorAvatar'] ?? json['userAvatar'])?.toString();

    // Generate user handle from name or email if not provided
    String userHandle =
        json['creatorUsername']?.toString() ??
        json['userHandle']?.toString() ??
        '';
    final audience = enumValue(json['audience'], const {
      1: 'Public',
      2: 'Private',
      3: 'FollowersOnly',
      4: 'Restricted',
    }, 'Public');

    // Extract reaction/engagement counts
    final likes = (json['reactionCount'] ?? json['likesCount'] ?? 0) as num;
    final comments =
        (json['commentCount'] ?? json['commentsCount'] ?? 0) as num;
    final shares = (json['repostCount'] ?? json['sharesCount'] ?? 0) as num;
    final quotes = (json['quoteCount'] ?? 0) as num;

    return PostModel(
      // Use available fields from API
      id: id,
      userId: userId,
      userName: userName,
      // Use empty string as fallback instead of generating URL - UI will show icon
      userAvatar: userAvatar ?? '',
      userHandle: userHandle,
      userRole: '',
      institutionName: json['institutionName']?.toString(),
      institutionAcronym: json['institutionAcronym']?.toString(),
      institutionLogoUrl: json['institutionLogoUrl']?.toString(),
      content: (json['content'] ?? '').toString(),
      audience: audience,
      images: parseMediaUrls(json['mediaUrls']),
      createdAt:
          json['createdAt'] != null
              ? DateTime.tryParse(json['createdAt'].toString()) ??
                  DateTime.now()
              : DateTime.now(),
      likes: likes.toInt(),
      comments: comments.toInt(),
      shares: shares.toInt(),
      quotes: quotes.toInt(),
      type: getPostType(json['contentType']),
      link: json['link'],
      postType: parsedPostType,
      parentId: json['parentId']?.toString(),
      parentPost:
          rawParentPost is Map
              ? PostModel.fromJson(Map<String, dynamic>.from(rawParentPost))
              : null,
      originalPostUnavailable: json['originalPostUnavailable'] == true,
    );
  }

  // Convert to JSON for API requests - simplified structure as per requirements
  Map<String, dynamic> toJson() {
    String getContentType() {
      switch (type) {
        case PostType.image:
          return images.isNotEmpty ? 'Image' : 'Text';
        case PostType.link:
          return 'Link';
        case PostType.text:
          return 'Text';
      }
    }

    return {
      'content': content,
      'contentType': getContentType(),
      'mediaUrls': images,
      'audience': audience,
      'postType': 'Original',
    };
  }

  // Create a mock post for testing
  factory PostModel.mockText() {
    return PostModel(
      id: '1',
      userId: '1',
      userName: 'Victory Ekpenyong',
      userAvatar: 'https://randomuser.me/api/portraits/women/1.jpg',
      userHandle: '@VickyEK',
      userRole: 'Computer Science',
      content:
          'Lorem ipsum dolor sit amet consectetur. Molestie vulputate lobortis id eu nisi est.',
      createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      likes: 0,
      comments: 0,
      shares: 0,
      type: PostType.text,
    );
  }

  factory PostModel.mockImage() {
    return PostModel(
      id: '2',
      userId: '1',
      userName: 'Victory Ekpenyong',
      userAvatar: 'https://randomuser.me/api/portraits/women/1.jpg',
      userHandle: '@VickyEK',
      userRole: 'Computer Science',
      content:
          'Lorem ipsum dolor sit amet consectetur. Molestie vulputate lobortis id eu nisi est.',
      images: ['assets/images/Group 13.png', 'assets/images/Group 13.png'],
      createdAt: DateTime.now().subtract(const Duration(hours: 3)),
      likes: 0,
      comments: 0,
      shares: 0,
      type: PostType.image,
    );
  }

  factory PostModel.mockLink() {
    return PostModel(
      id: '3',
      userId: '1',
      userName: 'Victory Ekpenyong',
      userAvatar: 'https://randomuser.me/api/portraits/women/1.jpg',
      userHandle: '@VickyEK',
      userRole: 'Computer Science',
      content: 'Check out this great resource for Flutter development!',
      images: ['assets/images/Group 13.png'],
      createdAt: DateTime.now().subtract(const Duration(hours: 1)),
      likes: 0,
      comments: 0,
      shares: 0,
      type: PostType.link,
      link: 'https://flutter.dev/docs/get-started/codelab',
    );
  }
}
