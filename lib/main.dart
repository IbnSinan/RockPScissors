import 'package:flutter/material.dart';

import 'package:rock_paper_scissors/game/stats_controller.dart';
import 'package:rock_paper_scissors/rock_paper_scissors.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final stats = StatsController();
  await stats.load();
  runApp(RockPaperScissorsApp(stats: stats));
}
