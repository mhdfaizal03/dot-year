import 'package:delight/widgets/nav_bar.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DotifyOnboarding extends StatefulWidget {
  const DotifyOnboarding({super.key});

  @override
  State<DotifyOnboarding> createState() => _DotifyOnboardingState();
}

class _DotifyOnboardingState extends State<DotifyOnboarding> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  // Data for the onboarding screens
  final List<Map<String, String>> _onboardingData = [
    {
      "title": "Dotify",
      "subtitle": "WELCOME TO",
      "description":
          "The minimalist way to visualize your year, track your goals, and monitor your daily moods.",
      "buttonText": "Get Started",
    },
    {
      "title": "Stay motivated till the last day",
      "subtitle": "",
      "description":
          "Dotify helps you visualize your progress, celebrate small wins, and maintain your streak all year long.",
      "buttonText": "Start my year",
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A120A), // Signature Dark Background
      body: SafeArea(
        child: Column(
          children: [
            // Skip Button (Only on first page)
            Align(
              alignment: Alignment.topRight,
              child: TextButton(
                onPressed: () async {
                  final prefs = await SharedPreferences.getInstance();
                  await prefs.setBool('onboarding_complete', true);
                  if (context.mounted) {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (context) => const NavBar()),
                    );
                  }
                },
                child: const Text(
                  "SKIP",
                  style: TextStyle(color: Colors.white54, letterSpacing: 1.2),
                ),
              ),
            ),

            // Carousel Area
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (index) => setState(() => _currentPage = index),
                itemCount: _onboardingData.length,
                itemBuilder: (context, index) {
                  return _buildPageContent(index);
                },
              ),
            ),

            // Page Indicator
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                _onboardingData.length,
                (index) => _buildIndicator(index),
              ),
            ),
            const SizedBox(height: 40),

            // Action Button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: SizedBox(
                width: double.infinity,
                height: 65,
                child: ElevatedButton(
                  onPressed: () async {
                    if (_currentPage < _onboardingData.length - 1) {
                      _pageController.nextPage(
                        duration: const Duration(milliseconds: 400),
                        curve: Curves.easeInOut,
                      );
                    } else {
                      // Save onboarding state
                      final prefs = await SharedPreferences.getInstance();
                      await prefs.setBool('onboarding_complete', true);

                      // Navigate to Home
                      if (context.mounted) {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const NavBar(),
                          ),
                        );
                      }
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF13EC3B), // Neon Green
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(35),
                    ),
                    elevation: 10,
                    shadowColor: const Color(0xFF13EC3B).withOpacity(0.3),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        _onboardingData[_currentPage]["buttonText"]!,
                        style: const TextStyle(
                          color: Colors.black,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Icon(Icons.arrow_forward, color: Colors.black),
                    ],
                  ),
                ),
              ),
            ),

            // Footer Text
            if (_currentPage == 1)
              const Padding(
                padding: EdgeInsets.only(top: 15, bottom: 20),
                child: Text(
                  "FINAL STEP OF SETUP",
                  style: TextStyle(
                    color: Colors.white24,
                    fontSize: 10,
                    letterSpacing: 1.2,
                  ),
                ),
              )
            else
              const SizedBox(height: 50),
          ],
        ),
      ),
    );
  }

  Widget _buildPageContent(int index) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        children: [
          // Graphic Area (Placeholder for your specific UI images)
          Expanded(
            flex: 3,
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFF161B16), // Surface Green
                borderRadius: BorderRadius.circular(40),
              ),
              child: Center(
                child: index == 0 ? _buildDotGrid() : _buildStreakGraphic(),
              ),
            ),
          ),
          const SizedBox(height: 60),

          // Text Content
          if (_onboardingData[index]["subtitle"]!.isNotEmpty)
            Text(
              _onboardingData[index]["subtitle"]!,
              style: const TextStyle(
                color: Color(0xFF13EC3B),
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
              ),
            ),
          const SizedBox(height: 10),
          Text(
            _onboardingData[index]["title"]!,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 42,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              _onboardingData[index]["description"]!,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white60,
                fontSize: 16,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIndicator(int index) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.symmetric(horizontal: 4),
      height: 6,
      width: _currentPage == index ? 24 : 10,
      decoration: BoxDecoration(
        color: _currentPage == index ? const Color(0xFF13EC3B) : Colors.white24,
        borderRadius: BorderRadius.circular(3),
      ),
    );
  }

  // Helper for the Dot Grid Graphic (Page 1)
  Widget _buildDotGrid() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Wrap(
          spacing: 15,
          runSpacing: 15,
          children: List.generate(
            24,
            (i) => Icon(
              Icons.circle,
              size: 8,
              color: i < 10 ? const Color(0xFF13EC3B) : Colors.white12,
            ),
          ),
        ),
        const SizedBox(height: 20),
        const CircleAvatar(
          backgroundColor: Color(0xFF13EC3B),
          child: Icon(Icons.grid_view_rounded, color: Colors.black),
        ),
      ],
    );
  }

  // Helper for the Streak Graphic (Page 2)
  Widget _buildStreakGraphic() {
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: 260,
          height: 80,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(
            color: const Color(0xFF13EC3B).withOpacity(0.1),
            border: Border.all(color: const Color(0xFF13EC3B), width: 2),
            borderRadius: BorderRadius.circular(40),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: List.generate(
              7,
              (index) => CircleAvatar(
                radius: 12,
                backgroundColor: index < 5
                    ? const Color(0xFF13EC3B)
                    : Colors.white.withOpacity(0.1),
                child: index < 5
                    ? const Icon(Icons.check, size: 16, color: Colors.black)
                    : null,
              ),
            ),
          ),
        ),
        Positioned(
          top: -10,
          right: -10,
          child: CircleAvatar(
            radius: 24,
            backgroundColor: const Color(0xFF13EC3B),
            child: const Icon(
              Icons.local_fire_department,
              color: Colors.black,
              size: 28,
            ),
          ),
        ),
      ],
    );
  }
}
