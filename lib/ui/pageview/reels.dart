
import 'package:material_ui/material_ui.dart';

class ReelsScreen extends StatelessWidget {
  const ReelsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: const Text("Reels"),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.camera_alt_outlined),
          ),
        ],
      ),

      body: PageView.builder(
        scrollDirection: Axis.vertical,
        itemCount: 10,
        itemBuilder: (context, index) {
          return Stack(
            fit: StackFit.expand,
            children: [
              Image.network(
                "https://picsum.photos/seed/${index + 1}/500/900",
                fit: BoxFit.cover,
              ),

              Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black87,
                    ],
                  ),
                ),
              ),

              const Center(
                child: Icon(
                  Icons.play_circle_outline,
                  color: Colors.white,
                  size: 65,
                ),
              ),

              const Positioned(
                right: 15,
                bottom: 100,
                child: Column(
                  children: [
                    Icon(
                      Icons.favorite_border,
                      color: Colors.white,
                      size: 32,
                    ),
                    Text(
                      "1.2K",
                      style: TextStyle(color: Colors.white),
                    ),

                    SizedBox(height: 20),

                    Icon(
                      Icons.chat_bubble_outline,
                      color: Colors.white,
                      size: 30,
                    ),
                    Text(
                      "120",
                      style: TextStyle(color: Colors.white),
                    ),

                    SizedBox(height: 20),

                    Icon(
                      Icons.share,
                      color: Colors.white,
                      size: 30,
                    ),
                  ],
                ),
              ),

              const Positioned(
                bottom: 25,
                left: 16,
                right: 70,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          child: Icon(Icons.person),
                        ),
                        SizedBox(width: 10),
                        Text(
                          "@ahmed_ali",
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 12),
                    Text(
                      "Explore the beautiful world 🌍",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      "♫ Original audio",
                      style: TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}