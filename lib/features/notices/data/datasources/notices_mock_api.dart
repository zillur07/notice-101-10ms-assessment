import 'package:dio/dio.dart';

class NoticesMockApi {
  NoticesMockApi({Dio? dio})
    : _dio = dio ?? Dio(BaseOptions(baseUrl: 'https://mock.notice101.local')) {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          if (options.path == '/notices') {
            await Future<void>.delayed(const Duration(seconds: 5));
            if (failNextLoad) {
              failNextLoad = false;
              return handler.reject(
                DioException(
                  requestOptions: options,
                  type: DioExceptionType.connectionError,
                  message: 'Mock load failure',
                ),
              );
            }

            final filter = options.queryParameters['filter'];
            final source = filter == 'unread'
                ? _items.where((e) => e['is_read'] == false)
                : _items;

            return handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: {
                  'server_time': DateTime.now().toIso8601String(),
                  'notices': source
                      .map((e) => Map<String, dynamic>.from(e))
                      .toList(),
                },
              ),
            );
          }

          final readMatch = RegExp(r'^/notices/([^/]+)/read$')
              .firstMatch(options.path);
          if (readMatch != null && options.method.toUpperCase() == 'POST') {
            await Future<void>.delayed(const Duration(milliseconds: 500));
            if (failNextSave) {
              failNextSave = false;
              return handler.reject(
                DioException(
                  requestOptions: options,
                  type: DioExceptionType.badResponse,
                  message: 'Mock save failure',
                ),
              );
            }

            final id = readMatch.group(1);
            for (final item in _items) {
              if (item['id'] == id) {
                item['is_read'] = true;
              }
            }

            return handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: {'id': id, 'is_read': true},
              ),
            );
          }

          if (options.path == '/notices/read-all' &&
              options.method.toUpperCase() == 'POST') {
            await Future<void>.delayed(const Duration(milliseconds: 500));
            if (failNextSave) {
              failNextSave = false;
              return handler.reject(
                DioException(
                  requestOptions: options,
                  type: DioExceptionType.badResponse,
                  message: 'Mock save-all failure',
                ),
              );
            }

            var updatedCount = 0;
            for (final item in _items) {
              if (item['is_read'] == false) {
                item['is_read'] = true;
                updatedCount++;
              }
            }

            return handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: {'updated': updatedCount},
              ),
            );
          }

          handler.next(options);
        },
      ),
    );
  }

  final Dio _dio;
  bool failNextLoad = false;
  bool failNextSave = false;

  final List _items = [
    {
      'id': 'n_001',
      'category': 'classes',
      'title_en': 'Class rescheduled',
      'title_bn': 'ক্লাসের সময় পরিবর্তন',
      'body_en': "Tomorrow's Math class moves from 4 PM to 5 PM.",
      'body_bn': 'আগামীকালের গণিত ক্লাস বিকাল ৪টার বদলে ৫টায় হবে।',
      'published_at': '09:45:00',
      'is_read': false,
    },
    {
      'id': 'n_002',
      'category': 'general',
      'title_en': 'Holiday notice',
      'title_bn': 'ছুটির বিজ্ঞপ্তি',
      'body_en': 'Classes will be off on Monday for the national holiday.',
      'body_bn': 'জাতীয় ছুটির কারণে সোমবার ক্লাস বন্ধ থাকবে।',
      'published_at': '11:59:59',
      'is_read': true,
    },
    {
      'id': 'n_003',
      'category': 'exams',
      'title_en': 'Exam reminder',
      'title_bn': 'পরীক্ষার অনুস্মারক',
      'body_en':
          'Model Test 2 starts tomorrow at 10 AM. Be ready 10 minutes early.',
      'body_bn': 'মডেল টেস্ট ২ আগামীকাল সকাল ১০টায় শুরু হবে। ১০ মিনিট আগে প্রস্তুত থাকুন।',
      'published_at': '16:00:01',
      'is_read': false,
    },
    {
      'id': 'n_004',
      'category': 'general',
      'title_en': 'App update available',
      'title_bn': 'অ্যাপের নতুন সংস্করণ এসেছে',
      'body_en': 'Update the app to get the latest fixes and features.',
      'body_bn': 'সর্বশেষ ফিক্স ও ফিচার পেতে অ্যাপ আপডেট করুন।',
      'published_at': '17:30:00',
      'is_read': true,
    },
    {
      'id': 'n_005',
      'category': 'classes',
      'title_en': 'Live class recording available',
      'title_bn': 'লাইভ ক্লাসের রেকর্ডিং পাওয়া যাচ্ছে',
      'body_en': "Yesterday's English class recording is now available.",
      'body_bn': 'গতকালের ইংরেজি ক্লাসের রেকর্ডিং এখন পাওয়া যাচ্ছে।',
      'published_at': '19:00:00',
      'is_read': true,
    },
    {
      'id': 'n_006',
      'category': 'exams',
      'title_en': 'Syllabus for weekly quiz',
      'title_bn': 'সাপ্তাহিক কুইজের সিলেবাস',
      'body_en': 'Chapters 1 to 3 of Physics are included in this Friday quiz.',
      'body_bn': 'আগামী শুক্রবারের কুইজে পদার্থবিজ্ঞানের ১ থেকে ৩ নম্বর অধ্যায় অন্তর্ভুক্ত থাকবে।',
      'published_at': 'Yesterday',
      'is_read': false,
    },
    {
      'id': 'n_007',
      'category': 'general',
      'title_en': 'Library book return reminder',
      'title_bn': 'লাইব্রেরির বই ফেরতের অনুস্মারক',
      'body_en': 'Please return borrowed books before Thursday afternoon.',
      'body_bn': 'বৃহস্পতিবার দুপুরের আগে ধার নেওয়া বইগুলো ফেরত দিন।',
      'published_at': 'Yesterday',
      'is_read': false,
    },
    {
      'id': 'n_008',
      'category': 'classes',
      'title_en': 'Lab session room changed',
      'title_bn': 'ল্যাব সেশনের রুম পরিবর্তন',
      'body_en':
          'Computer Lab session will take place in Room 302 instead of 204.',
      'body_bn':
          'কম্পিউটার ল্যাব সেশন ২০৪ নম্বর রুমের পরিবর্তে ৩০২ নম্বর রুমে হবে।',
      'published_at': 'Mon',
      'is_read': true,
    },
    {
      'id': 'n_009',
      'category': 'exams',
      'title_en': 'Mid-term seat plan published',
      'title_bn': 'মিড-টার্ম সিট প্ল্যান প্রকাশিত',
      'body_en':
          'Check your roll number on the notice board for seat allocation.',
      'body_bn': 'আসন বণ্টনের জন্য নোটিস বোর্ডে আপনার রোল নম্বর যাচাই করুন।',
      'published_at': 'Mon',
      'is_read': false,
    },
    {
      'id': 'n_010',
      'category': 'general',
      'title_en': 'Campus clean-up drive',
      'title_bn': 'ক্যাম্পাস পরিচ্ছন্নতা অভিযান',
      'body_en':
          'Volunteers are welcome to join the morning clean-up drive at 8 AM.',
      'body_bn': 'সকাল ৮টায় পরিচ্ছন্নতা অভিযানে স্বেচ্ছাসেবকদের অংশগ্রহণের আহ্বান জানানো হচ্ছে।',
      'published_at': 'Sun',
      'is_read': true,
    },
    {
      'id': 'n_011',
      'category': 'classes',
      'title_en': 'Extra doubt-clearing class',
      'title_bn': 'অতিরিক্ত ডাউট-ক্লিয়ারিং ক্লাস',
      'body_en':
          'An extra problem-solving session is scheduled for Saturday at 3 PM.',
      'body_bn': 'শনিবার বিকাল ৩টায় একটি অতিরিক্ত সমস্যা সমাধান ক্লাস নির্ধারিত হয়েছে।',
      'published_at': 'Sun',
      'is_read': false,
    },
    {
      'id': 'n_012',
      'category': 'exams',
      'title_en': 'Practical viva schedule',
      'title_bn': 'ব্যবহারিক ভাইভা সময়সূচি',
      'body_en':
          'Bring your practical notebook and ID card for the upcoming viva.',
      'body_bn':
          'আসন্ন ভাইভার জন্য প্র্যাকটিক্যাল খাতা এবং আইডি কার্ড সঙ্গে আনুন।',
      'published_at': 'Sun',
      'is_read': false,
    },
  ];

  Future<List<Map<String, dynamic>>> getNotices({
    bool unreadOnly = false,
  }) async {
    final response = await _dio.get(
      '/notices',
      queryParameters: unreadOnly ? {'filter': 'unread'} : null,
    );
    final rawNotices =
        (response.data?['notices'] as List<dynamic>? ?? const []);
    return rawNotices.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  Future<void> markAsRead(String id) async {
    await _dio.post('/notices/$id/read');
  }

  Future<void> markAllAsRead() async {
    await _dio.post('/notices/read-all');
  }
}
