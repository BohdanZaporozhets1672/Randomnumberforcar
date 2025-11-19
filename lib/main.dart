import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:math';

void main() => runApp(const RealisticPlatesApp());

class RealisticPlatesApp extends StatelessWidget {
  const RealisticPlatesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Realistic Plates 2025',
      theme: ThemeData(fontFamily: 'GoogleSans', useMaterial3: true),
      home: const PlateScreen(),
    );
  }
}

// ------------------------------------------------------------
// COUNTRY MODEL
// ------------------------------------------------------------
class Country {
  final String name;
  final String code;
  final String Function() generator;

  const Country({
    required this.name,
    required this.code,
    required this.generator,
  });
}

// ------------------------------------------------------------
// MAIN SCREEN
// ------------------------------------------------------------
class PlateScreen extends StatefulWidget {
  const PlateScreen({super.key});

  @override
  State<PlateScreen> createState() => _PlateScreenState();
}

class _PlateScreenState extends State<PlateScreen>
    with SingleTickerProviderStateMixin {
  final Random rnd = Random();
  int currentCountryIndex = 0;
  String currentPlate = '';

  late AnimationController controller;
  late Animation<double> scaleAnimation;
  late Animation<double> fadeAnimation;

  final List<Country> countries = [
    Country(
      name: 'Україна',
      code: 'UA',
      generator: () {
        final regions = [
          'AA', 'AB', 'AC', 'AE', 'AH', 'AI', 'AK', 'AM', 'AO', 'AP', 'AT', 'AX',
          'BA', 'BB', 'BC', 'BE', 'BH', 'BI', 'BK', 'BM', 'BO', 'BP', 'BT', 'BX',
          'KA', 'KB', 'KI', 'KO'
        ];
        final prefix = regions[Random().nextInt(regions.length)];
        final suffix = regions[Random().nextInt(regions.length)];
        final num = Random().nextInt(9999).toString().padLeft(4, '0');
        return "$prefix $num $suffix";
      },
    ),
    Country(
      name: 'Polska',
      code: 'PL',
      generator: () {
        const letters = 'ABCDEFGHJKLMNOPRSTUVWXYZ';
        final l1 = letters[Random().nextInt(letters.length)];
        final l2 = letters[Random().nextInt(letters.length)];
        final num = Random().nextInt(99999).toString().padLeft(5, '0');
        return "$l1$l2 $num";
      },
    ),
  ];

  @override
  void initState() {
    super.initState();
    controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 380),
    );
    scaleAnimation = Tween<double>(begin: 0.82, end: 1.0).animate(
      CurvedAnimation(parent: controller, curve: Curves.easeOutBack),
    );
    fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: controller, curve: Curves.easeIn),
    );
    generatePlate();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void generatePlate() {
    setState(() {
      currentPlate = countries[currentCountryIndex].generator();
    });
    controller.forward(from: 0);
    HapticFeedback.lightImpact();
  }

  void changeCountry(int index) {
    if (currentCountryIndex != index) {
      setState(() => currentCountryIndex = index);
      generatePlate();
    }
  }

  // ------------------------------------------------------------
  // FLAGS
  // ------------------------------------------------------------
  Widget buildUAFlag() {
    return Container(
      width: 60,
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(7),
          bottomLeft: Radius.circular(7),
        ),
        border: Border.all(color: Colors.black, width: 1.4),
      ),
      child: Column(
        children: [
          Expanded(
            flex: 4,
            child: Container(color: const Color(0xFF005BBB)),
          ),
          Expanded(
            flex: 3,
            child: Container(color: const Color(0xFFFFD500)),
          ),
        ],
      ),
    );
  }

  Widget buildPLFlag() {
    return Container(
      width: 60,
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(7),
          bottomLeft: Radius.circular(7),
        ),
        border: Border.all(color: Colors.black, width: 1.4),
      ),
      child: Column(
        children: [
          Expanded(
            child: Container(
              color: Colors.white,
              child: const Center(
                child: Text(
                  "EU",
                  style: TextStyle(
                    color: Color(0xFF003399),
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
          Container(
            height: 28,
            color: const Color(0xFFDC143C),
            child: const Center(
              child: Text(
                "PL",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------
  // PLATE
  // ------------------------------------------------------------
  Widget numberPlateContainer({
    required Widget flag,
    required String plate,
    required double fontSize,
  }) {
    return Container(
      width: 420,
      height: 96,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.black, width: 3),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.4),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Container(
        margin: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.black, width: 1.5),
        ),
        child: Row(
          children: [
            flag,
            Expanded(
              child: Center(
                child: Text(
                  plate,
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: fontSize,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 4,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 20),
          ],
        ),
      ),
    );
  }

  Widget buildUANumber(String plate) => numberPlateContainer(
    flag: buildUAFlag(),
    plate: plate,
    fontSize: 42,
  );

  Widget buildPLNumber(String plate) => numberPlateContainer(
    flag: buildPLFlag(),
    plate: plate,
    fontSize: 40,
  );

  // ------------------------------------------------------------
  // BUILD UI
  // ------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          // КОСМІЧНИЙ ФОН
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF0F0C29),
                  Color(0xFF302B63),
                  Color(0xFF24243E),
                ],
                stops: [0.0, 0.5, 1.0],
              ),
            ),
            child: Stack(
              children: [
                // Світлові плями
                Positioned(
                  top: -120,
                  left: -120,
                  child: Container(
                    width: 600,
                    height: 600,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          Colors.blueAccent.withOpacity(0.25),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: -150,
                  right: -100,
                  child: Container(
                    width: 700,
                    height: 700,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          Colors.purpleAccent.withOpacity(0.22),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // КОНТЕНТ
          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 50),
                Text(
                  'Генератор номерів',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.98),
                    fontSize: 34,
                    fontWeight: FontWeight.bold,
                    shadows: [
                      Shadow(
                        color: Colors.blueAccent.withOpacity(0.5),
                        blurRadius: 20,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 60),

                // Анімований номер
                AnimatedBuilder(
                  animation: controller,
                  builder: (context, child) {
                    return Opacity(
                      opacity: fadeAnimation.value,
                      child: Transform.scale(
                        scale: scaleAnimation.value,
                        child: child,
                      ),
                    );
                  },
                  child: currentCountryIndex == 0
                      ? buildUANumber(currentPlate)
                      : buildPLNumber(currentPlate),
                ),

                const SizedBox(height: 60),

                // Кнопка
                ElevatedButton.icon(
                  onPressed: generatePlate,
                  icon: const Icon(Icons.refresh_rounded, size: 32),
                  label: const Text(
                    'Новий номер',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueAccent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 20),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    elevation: 20,
                    shadowColor: Colors.blueAccent.withOpacity(0.7),
                  ),
                ),

                const SizedBox(height: 50),

                // Вибір країни
                SizedBox(
                  height: 110,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: countries.length,
                    itemBuilder: (context, i) {
                      final c = countries[i];
                      final selected = i == currentCountryIndex;

                      return GestureDetector(
                        onTap: () => changeCountry(i),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeOutCubic,
                          margin: const EdgeInsets.symmetric(horizontal: 12),
                          width: 160,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            gradient: LinearGradient(
                              colors: selected
                                  ? [Colors.blueAccent, Colors.lightBlueAccent.shade400]
                                  : [Colors.white.withOpacity(0.12), Colors.white.withOpacity(0.06)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            boxShadow: selected
                                ? [
                              BoxShadow(
                                color: Colors.blueAccent.withOpacity(0.6),
                                blurRadius: 24,
                                offset: const Offset(0, 10),
                              )
                            ]
                                : null,
                            border: selected
                                ? Border.all(color: Colors.white.withOpacity(0.4), width: 2)
                                : null,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                c.code,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 32,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                c.name,
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.9),
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}