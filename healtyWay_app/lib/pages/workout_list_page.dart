import 'package:flutter/material.dart';

class WorkoutListPage extends StatelessWidget {
  final String category;
  final IconData icon;
  final Color color;

  const WorkoutListPage({
    super.key,
    required this.category,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final videos = _getVideosForCategory(category);

    return Scaffold(
      backgroundColor: const Color(0xFFF4F4EE),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(category, style: const TextStyle(color: Colors.black)),
        iconTheme: const IconThemeData(color: Colors.black),
      ),

      body: ListView.separated(
        padding: const EdgeInsets.all(22),
        itemCount: videos.length + 1,
        separatorBuilder: (_, __) => const SizedBox(height: 18),
        itemBuilder: (context, index) {

          if (index == 0) {
            return Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12.withOpacity(.07),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: color.withOpacity(.25),
                    child: Icon(icon, color: color, size: 28),
                  ),
                  const SizedBox(width: 14),
                  Text("$category Workouts",
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.w700)),
                ],
              ),
            );
          }

          final video = videos[index - 1];

          return Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              gradient: LinearGradient(
                colors: [color.withOpacity(.9), color.withOpacity(.6)],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
            ),

            child: Row(
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: Colors.white,
                  child: Icon(icon, color: color, size: 26),
                ),

                const SizedBox(width: 14),

                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(video.title,
                        style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                            color: Colors.white)),
                    const SizedBox(height: 4),
                    Text("${video.duration}  •  ${video.calories}",
                        style: const TextStyle(color: Colors.white70, fontSize: 13))
                  ],
                )
              ],
            ),
          );
        },
      ),
    );
  }

  List<_WorkoutVideo> _getVideosForCategory(String c) {
    if (c == "Cardio") {
      return [
        _WorkoutVideo("Fast Cardio", "20 min", "150 cal"),
        _WorkoutVideo("HIIT Cardio", "30 min", "260 cal"),
        _WorkoutVideo("Fat Burn Cardio", "25 min", "300 cal"),
        _WorkoutVideo("Low Impact Cardio", "15 min", "120 cal"),
      ];
    }
    if (c == "Strength") {
      return [
        _WorkoutVideo("Full Body", "35 min", "320 cal"),
        _WorkoutVideo("Dumbbell Session", "30 min", "290 cal"),
        _WorkoutVideo("Legs & Glutes", "40 min", "350 cal"),
        _WorkoutVideo("Upper Body", "25 min", "240 cal"),
      ];
    }
    if (c == "Yoga") {
      return [
        _WorkoutVideo("Soft Morning Yoga", "20 min", "100 cal"),
        _WorkoutVideo("Evening Relax", "30 min", "130 cal"),
        _WorkoutVideo("Flex Yoga", "25 min", "110 cal"),
        _WorkoutVideo("Beginner Yoga", "15 min", "90 cal"),
      ];
    }
    if (c == "Flexibility") {
      return [
        _WorkoutVideo("Deep Stretch", "18 min", "60 cal"),
        _WorkoutVideo("Leg Stretch", "20 min", "75 cal"),
        _WorkoutVideo("Back Stretch", "15 min", "55 cal"),
        _WorkoutVideo("Beginner Flex", "22 min", "70 cal"),
      ];
    }
    return [];
  }
}

class _WorkoutVideo {
  final String title;
  final String duration;
  final String calories;
  _WorkoutVideo(this.title, this.duration, this.calories);
}
