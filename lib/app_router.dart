import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'screens/home_screen.dart';
import 'screens/topic_screen.dart';
import 'screens/reader_screen.dart';

final appRouter = GoRouter(
  routes: [
    GoRoute(
      path: '/',
      builder: (_, __) => const HomeScreen(),
      routes: [
        GoRoute(
          path: 'topic',
          builder: (_, state) {
            final domain = state.uri.queryParameters['domain']!;
            return TopicScreen(domain: domain);
          },
          routes: [
            GoRoute(
              path: 'reader',
              builder: (_, state) {
                final domain = state.uri.queryParameters['domain']!;
                final topic = state.uri.queryParameters['topic']!;
                final docId = state.uri.queryParameters['docId'];
                return ReaderScreen(domain: domain, topic: topic, docId: docId);
              },
            ),
          ],
        ),
      ],
    ),
  ],
);
