import 'package:flutter/material.dart';
import 'dart:math' as math;

void main() {
  runApp(const CrescentlyApp());
}

class CrescentlyApp extends StatelessWidget {
  const CrescentlyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Crescently',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: const Color(0xFF1a1a2e),
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      home: const AnaSayfa(),
    );
  }
}

class AnaSayfa extends StatefulWidget {
  const AnaSayfa({super.key});

  @override
  State<AnaSayfa> createState() => _AnaSayfaState();
}

class _AnaSayfaState extends State<AnaSayfa> with TickerProviderStateMixin {
  int bugunGun = 1;
  List<bool> orucTakip = List.filled(30, false);
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    int tutulanGun = orucTakip.where((e) => e).length;
    double ilerlemeyuzde = (tutulanGun / 30) * 100;

    return Scaffold(
      backgroundColor: const Color(0xFF0f0f1e),
      body: CustomScrollView(
        slivers: [
          // Özel AppBar
          SliverAppBar(
            expandedHeight: 200,
            floating: false,
            pinned: true,
            backgroundColor: Colors.transparent,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      const Color(0xFF1a1a2e),
                      const Color(0xFF16213e),
                      const Color(0xFF0f3460),
                    ],
                  ),
                ),
                child: SafeArea(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AnimatedBuilder(
                        animation: _controller,
                        builder: (context, child) {
                          return Transform.rotate(
                            angle: _controller.value * 2 * math.pi,
                            child: Icon(
                              Icons.nightlight_round,
                              size: 60,
                              color: Colors.amber.shade300,
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 15),
                      ShaderMask(
                        shaderCallback: (bounds) => LinearGradient(
                          colors: [
                            Colors.amber.shade300,
                            Colors.orange.shade400,
                          ],
                        ).createShader(bounds),
                        child: const Text(
                          'Crescently',
                          style: TextStyle(
                            fontSize: 36,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            letterSpacing: 2,
                          ),
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        'Ramazan ${DateTime.now().year}',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.white.withOpacity(0.7),
                          letterSpacing: 1,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // İçerik
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // İlerleme Kartı
                  Container(
                    padding: const EdgeInsets.all(25),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          const Color(0xFF16213e),
                          const Color(0xFF0f3460),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(25),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.3),
                          blurRadius: 15,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Gün $bugunGun',
                                  style: TextStyle(
                                    fontSize: 28,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.amber.shade300,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  '30 günün $bugunGun\'inci günü',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.white.withOpacity(0.7),
                                  ),
                                ),
                              ],
                            ),
                            Container(
                              padding: const EdgeInsets.all(15),
                              decoration: BoxDecoration(
                                color: Colors.amber.shade300.withOpacity(0.2),
                                shape: BoxShape.circle,
                              ),
                              child: Text(
                                '$tutulanGun',
                                style: TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.amber.shade300,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: LinearProgressIndicator(
                            value: tutulanGun / 30,
                            minHeight: 12,
                            backgroundColor: Colors.white.withOpacity(0.1),
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.amber.shade300,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          '${ilerlemeyuzde.toStringAsFixed(1)}% Tamamlandı',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.white.withOpacity(0.7),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 25),

                  // Bugünün Orucu
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: orucTakip[bugunGun - 1]
                            ? [Colors.green.shade600, Colors.green.shade700]
                            : [
                                const Color(0xFF16213e),
                                const Color(0xFF1a1a2e),
                              ],
                      ),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: orucTakip[bugunGun - 1]
                            ? Colors.green.shade400
                            : Colors.white.withOpacity(0.1),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          orucTakip[bugunGun - 1]
                              ? Icons.check_circle
                              : Icons.radio_button_unchecked,
                          color: Colors.white,
                          size: 40,
                        ),
                        const SizedBox(width: 15),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Bugünün Orucu',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                orucTakip[bugunGun - 1]
                                    ? 'Maşallah, tutuldu'
                                    : 'Henüz işaretlenmedi',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.white.withOpacity(0.8),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Switch(
                          value: orucTakip[bugunGun - 1],
                          onChanged: (deger) {
                            setState(() {
                              orucTakip[bugunGun - 1] = deger;
                            });
                          },
                          activeColor: Colors.amber.shade300,
                          inactiveThumbColor: Colors.white.withOpacity(0.5),
                          inactiveTrackColor: Colors.white.withOpacity(0.1),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 30),

                  // Özellikler Başlığı
                  Row(
                    children: [
                      Container(
                        width: 4,
                        height: 24,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.amber.shade300,
                              Colors.orange.shade400,
                            ],
                          ),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        'Özellikler',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // Özellik Kartları
                  _buildFeatureCard(
                    context,
                    icon: Icons.calendar_month,
                    title: 'Oruç Takvimi',
                    subtitle: '$tutulanGun/30 gün işaretlendi',
                    gradient: [Colors.teal.shade600, Colors.teal.shade800],
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => OrucTakvimiSayfa(
                            orucTakip: orucTakip,
                            bugunGun: bugunGun,
                            onUpdate: (yeniListe) {
                              setState(() {
                                orucTakip = yeniListe;
                              });
                            },
                          ),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 15),

                  Row(
                    children: [
                      Expanded(
                        child: _buildSmallFeatureCard(
                          context,
                          icon: Icons.spa,
                          title: 'Zikirmatik',
                          color: Colors.purple.shade700,
                          onTap: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Yakında eklenecek!'),
                                backgroundColor: Colors.purple,
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: _buildSmallFeatureCard(
                          context,
                          icon: Icons.menu_book,
                          title: 'Dualar',
                          color: Colors.blue.shade700,
                          onTap: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Yakında eklenecek!'),
                                backgroundColor: Colors.blue,
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 15),

                  _buildFeatureCard(
                    context,
                    icon: Icons.access_time_filled,
                    title: 'Namaz Vakitleri',
                    subtitle: 'İmsak, öğle, akşam, yatsı',
                    gradient: [Colors.orange.shade600, Colors.orange.shade800],
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Yakında eklenecek!'),
                          backgroundColor: Colors.orange,
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required List<Color> gradient,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: gradient,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: gradient[0].withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Icon(icon, color: Colors.white, size: 30),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.white.withOpacity(0.8),
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              color: Colors.white.withOpacity(0.8),
              size: 18,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSmallFeatureCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          children: [
            Icon(icon, color: Colors.white, size: 40),
            const SizedBox(height: 10),
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Oruç Takvimi Sayfası
class OrucTakvimiSayfa extends StatefulWidget {
  final List<bool> orucTakip;
  final int bugunGun;
  final Function(List<bool>) onUpdate;

  const OrucTakvimiSayfa({
    super.key,
    required this.orucTakip,
    required this.bugunGun,
    required this.onUpdate,
  });

  @override
  State<OrucTakvimiSayfa> createState() => _OrucTakvimiSayfaState();
}

class _OrucTakvimiSayfaState extends State<OrucTakvimiSayfa> {
  late List<bool> localOrucTakip;

  @override
  void initState() {
    super.initState();
    localOrucTakip = List.from(widget.orucTakip);
  }

  @override
  Widget build(BuildContext context) {
    int tutulanGun = localOrucTakip.where((e) => e).length;
    double ilerlemeyuzde = (tutulanGun / 30) * 100;

    return Scaffold(
      backgroundColor: const Color(0xFF0f0f1e),
      appBar: AppBar(
        title: const Text(
          'Oruç Takvimi',
          style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1),
        ),
        backgroundColor: const Color(0xFF1a1a2e),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  backgroundColor: const Color(0xFF16213e),
                  title: const Text(
                    'Nasıl Kullanılır?',
                    style: TextStyle(color: Colors.white),
                  ),
                  content: const Text(
                    'Her günün üzerine tıklayarak o günün orucunu işaretleyebilir veya işaretini kaldırabilirsiniz.\n\nYeşil: Oruç tutuldu\nGri: Oruç tutulmadı\nSarı çerçeve: Bugün',
                    style: TextStyle(color: Colors.white70),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(
                        'Anladım',
                        style: TextStyle(color: Colors.amber.shade300),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // İstatistik Kartı
          Container(
            margin: const EdgeInsets.all(20),
            padding: const EdgeInsets.all(25),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Colors.teal.shade600, Colors.teal.shade800],
              ),
              borderRadius: BorderRadius.circular(25),
              boxShadow: [
                BoxShadow(
                  color: Colors.teal.shade900.withOpacity(0.3),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildStatColumn('Tutulan', tutulanGun, Icons.check_circle),
                    Container(
                      height: 60,
                      width: 1,
                      color: Colors.white.withOpacity(0.3),
                    ),
                    _buildStatColumn('Kalan', 30 - tutulanGun, Icons.schedule),
                  ],
                ),
                const SizedBox(height: 20),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: tutulanGun / 30,
                    minHeight: 10,
                    backgroundColor: Colors.white.withOpacity(0.2),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  '${ilerlemeyuzde.toStringAsFixed(1)}% Tamamlandı',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),

          // Gün Başlıkları
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: const [
                Icon(Icons.calendar_today, color: Colors.white70, size: 20),
                SizedBox(width: 10),
                Text(
                  '30 Günlük Ramazan Takvimi',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 15),

          // Takvim Grid
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: GridView.builder(
                physics: const BouncingScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 6,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: 0.8,
                ),
                itemCount: 30,
                itemBuilder: (context, index) {
                  bool isBugun = index + 1 == widget.bugunGun;
                  bool tutuldu = localOrucTakip[index];

                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        localOrucTakip[index] = !localOrucTakip[index];
                        widget.onUpdate(localOrucTakip);
                      });
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: tutuldu
                            ? LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  Colors.green.shade400,
                                  Colors.green.shade600,
                                ],
                              )
                            : null,
                        color: tutuldu ? null : const Color(0xFF16213e),
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(
                          color: isBugun
                              ? Colors.amber.shade300
                              : tutuldu
                              ? Colors.green.shade700
                              : Colors.white.withOpacity(0.1),
                          width: isBugun ? 3 : 1,
                        ),
                        boxShadow: tutuldu
                            ? [
                                BoxShadow(
                                  color: Colors.green.withOpacity(0.3),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                ),
                              ]
                            : null,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '${index + 1}',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: tutuldu
                                  ? Colors.white
                                  : Colors.white.withOpacity(0.6),
                            ),
                          ),
                          const SizedBox(height: 5),
                          if (tutuldu)
                            Icon(
                              Icons.check_circle,
                              color: Colors.white,
                              size: 20,
                            )
                          else if (isBugun)
                            Icon(
                              Icons.today,
                              color: Colors.amber.shade300,
                              size: 18,
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildStatColumn(String label, int value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 30),
        const SizedBox(height: 10),
        Text(
          '$value',
          style: const TextStyle(
            fontSize: 36,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          label,
          style: const TextStyle(fontSize: 14, color: Colors.white70),
        ),
      ],
    );
  }
}
