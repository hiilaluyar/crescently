import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:math' as math;
import 'database/database_helper.dart';

void main() async {
  // ✅ ÇÖZÜM 1: Flutter binding'leri başlatılmalı
  WidgetsFlutterBinding.ensureInitialized();

  // Veritabanı kontrolü
  try {
    final db = await DatabaseHelper.instance.database;
    print('✅ Uygulama başlatıldı, veritabanı hazır');
    await DatabaseHelper.instance.debugBilgileri();
  } catch (e) {
    print('❌ Veritabanı başlatma hatası: $e');
  }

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
  late AnimationController _fadeController;
  bool _yukleniyor = true;

  final List<Map<String, String>> gunlukDualar = [
    {'dua': 'Rabbim, beni sabırlı kullarından eyle.', 'kaynak': 'Dua'},
    {
      'dua':
          'Rabbena atina fid-dünya haseneten ve fil ahireti haseneten ve kına azaben-nar',
      'kaynak': 'Bakara 201',
    },
    {
      'dua': 'Allahümme inneke afüvvün tuhibbül afve fa\'fü anni',
      'kaynak': 'Dua - Kadir Gecesi',
    },
    {'dua': 'Rabbim, ilmimi artır.', 'kaynak': 'Taha 114'},
    {'dua': 'Hasbünallahü ve ni\'mel vekil', 'kaynak': 'Al-i İmran 173'},
  ];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    )..repeat();

    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    )..forward();

    _verileriYukle();
  }

  Future<void> _verileriYukle() async {
    try {
      print('📥 Veriler yükleniyor...');
      final orucListesi = await DatabaseHelper.instance.orucTakipGetir();

      if (mounted) {
        setState(() {
          orucTakip = orucListesi;
          _yukleniyor = false;
        });
        print('✅ Veriler başarıyla yüklendi');
      }
    } catch (e) {
      print('❌ Veri yükleme hatası: $e');
      if (mounted) {
        setState(() {
          _yukleniyor = false;
        });

        // Kullanıcıya bildiri göster
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Veriler yüklenirken hata: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    }
  }

  // Oruç durumunu kaydet
  Future<void> _orucKaydet(int gun, bool tutuldu) async {
    try {
      await DatabaseHelper.instance.orucKaydet(gun, tutuldu);
      print('✅ Oruç kaydedildi: Gün $gun');

      // Başarı bildirimi (isteğe bağlı)
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              tutuldu ? 'Gün $gun işaretlendi ✓' : 'İşaret kaldırıldı',
            ),
            backgroundColor: tutuldu ? Colors.green : Colors.orange,
            duration: const Duration(milliseconds: 800),
          ),
        );
      }
    } catch (e) {
      print('❌ Oruç kaydetme hatası: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Kaydetme hatası: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_yukleniyor) {
      return Scaffold(
        backgroundColor: const Color(0xFF0f0f1e),
        body: Center(
          child: CircularProgressIndicator(color: Colors.amber.shade300),
        ),
      );
    }

    int tutulanGun = orucTakip.where((e) => e).length;
    double ilerlemeyuzde = (tutulanGun / 30) * 100;
    int gunlukDuaIndex = DateTime.now().day % gunlukDualar.length;

    return Scaffold(
      backgroundColor: const Color(0xFF0f0f1e),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 180,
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
                              size: 50,
                              color: Colors.amber.shade300,
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 12),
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
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            letterSpacing: 2,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Ramazan ${DateTime.now().year}',
                        style: TextStyle(
                          fontSize: 13,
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
          SliverToBoxAdapter(
            child: FadeTransition(
              opacity: _fadeController,
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Günün Duası Kartı
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Colors.indigo.shade700,
                            Colors.indigo.shade900,
                          ],
                        ),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.indigo.withOpacity(0.3),
                            blurRadius: 15,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.auto_awesome,
                                color: Colors.amber.shade300,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              const Text(
                                'Günün Duası',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white70,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            gunlukDualar[gunlukDuaIndex]['dua']!,
                            style: const TextStyle(
                              fontSize: 16,
                              color: Colors.white,
                              height: 1.5,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '- ${gunlukDualar[gunlukDuaIndex]['kaynak']}',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.amber.shade300,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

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
                                  gradient: LinearGradient(
                                    colors: [
                                      Colors.amber.shade300,
                                      Colors.orange.shade400,
                                    ],
                                  ),
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.amber.withOpacity(0.4),
                                      blurRadius: 10,
                                    ),
                                  ],
                                ),
                                child: Text(
                                  '$tutulanGun',
                                  style: const TextStyle(
                                    fontSize: 28,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black,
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
                              fontWeight: FontWeight.w600,
                              color: Colors.white.withOpacity(0.7),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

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
                              _orucKaydet(bugunGun, deger);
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
                    _buildFeatureCard(
                      context,
                      icon: Icons.spa,
                      title: 'Zikirmatik',
                      subtitle: 'Dilediğin zikri seç ve çek',
                      gradient: [
                        Colors.purple.shade600,
                        Colors.purple.shade800,
                      ],
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const ZikirmatikSayfa(),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 15),
                    _buildFeatureCard(
                      context,
                      icon: Icons.menu_book,
                      title: 'Dualar & Ayetler',
                      subtitle: 'Kısa ve öz dualar, ayetler',
                      gradient: [Colors.blue.shade600, Colors.blue.shade800],
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const DualarSayfa(),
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
                            icon: Icons.access_time_filled,
                            title: 'Namaz Vakitleri',
                            color: Colors.orange.shade700,
                            onTap: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Yakında eklenecek!'),
                                  backgroundColor: Colors.orange,
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 15),
                        Expanded(
                          child: _buildSmallFeatureCard(
                            context,
                            icon: Icons.star,
                            title: 'Sünnetler',
                            color: Colors.pink.shade700,
                            onTap: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Yakında eklenecek!'),
                                  backgroundColor: Colors.pink,
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 30),
                  ],
                ),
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
              textAlign: TextAlign.center,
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

// Dualar & Ayetler Sayfası
class DualarSayfa extends StatefulWidget {
  const DualarSayfa({super.key});

  @override
  State<DualarSayfa> createState() => _DualarSayfaState();
}

class _DualarSayfaState extends State<DualarSayfa> {
  final PageController _pageController = PageController(viewportFraction: 0.85);
  int _currentPage = 0;

  final List<Map<String, dynamic>> dualarVeAyetler = [
    {
      'metin':
          'Rabbena atina fid-dünya haseneten ve fil ahireti haseneten ve kına azaben-nar',
      'anlam':
          'Rabbimiz! Bize dünyada da iyilik ver, ahirette de iyilik ver ve bizi cehennem azabından koru.',
      'kaynak': 'Bakara 201',
      'renk': Colors.blue,
    },
    {
      'metin': 'Allahümme inneke afüvvün tuhibbül afve fa\'fü anni',
      'anlam': 'Allahım! Sen affedicisin, affetmeyi seversin. Beni affet.',
      'kaynak': 'Kadir Gecesi Duası',
      'renk': Colors.purple,
    },
    {
      'metin': 'Rabbi zidni ilma',
      'anlam': 'Rabbim! İlmimi artır.',
      'kaynak': 'Taha 114',
      'renk': Colors.teal,
    },
    {
      'metin': 'Hasbünallahü ve ni\'mel vekil',
      'anlam': 'Allah bize yeter, O ne güzel vekildir.',
      'kaynak': 'Al-i İmran 173',
      'renk': Colors.green,
    },
    {
      'metin': 'Rabbena la tüzig kulubena ba\'de iz hedaytena',
      'anlam':
          'Rabbimiz! Bizi hidayete erdirdikten sonra kalplerimizi eğriltme.',
      'kaynak': 'Al-i İmran 8',
      'renk': Colors.indigo,
    },
    {
      'metin': 'Rabbiğfir li ve tub aleyye',
      'anlam': 'Rabbim! Beni bağışla ve tevbemi kabul et.',
      'kaynak': 'Dua',
      'renk': Colors.orange,
    },
    {
      'metin': 'İnna lillahi ve inna ileyhi raciun',
      'anlam': 'Biz Allah\'a aidiz ve O\'na döneceğiz.',
      'kaynak': 'Bakara 156',
      'renk': Colors.deepPurple,
    },
    {
      'metin': 'Rabbena hab lena min ezvacina ve zürriyyatina kurrate a\'yun',
      'anlam':
          'Rabbimiz! Bize eşlerimizden ve çocuklarımızdan gözümüzün nuru olanları ver.',
      'kaynak': 'Furkan 74',
      'renk': Colors.pink,
    },
    {
      'metin': 'Rabbi yessir ve la tuassir',
      'anlam': 'Rabbim! Kolaylaştır, zorlaştırma.',
      'kaynak': 'Dua',
      'renk': Colors.cyan,
    },
    {
      'metin': 'Bismillahirrahmanirrahim',
      'anlam': 'Rahman ve Rahim olan Allah\'ın adıyla.',
      'kaynak': 'Fatiha 1',
      'renk': Colors.amber,
    },
  ];

  @override
  void initState() {
    super.initState();
    _pageController.addListener(() {
      int next = _pageController.page!.round();
      if (_currentPage != next) {
        setState(() {
          _currentPage = next;
        });
      }
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0f0f1e),
      appBar: AppBar(
        title: const Text(
          'Dualar & Ayetler',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF1a1a2e),
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          const SizedBox(height: 30),
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              itemCount: dualarVeAyetler.length,
              itemBuilder: (context, index) {
                final item = dualarVeAyetler[index];
                return AnimatedBuilder(
                  animation: _pageController,
                  builder: (context, child) {
                    double value = 1.0;
                    if (_pageController.position.haveDimensions) {
                      value = _pageController.page! - index;
                      value = (1 - (value.abs() * 0.3)).clamp(0.0, 1.0);
                    }
                    return Center(
                      child: SizedBox(
                        height: Curves.easeInOut.transform(value) * 500,
                        child: child,
                      ),
                    );
                  },
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 10),
                    padding: const EdgeInsets.all(30),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [item['renk'].shade600, item['renk'].shade800],
                      ),
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [
                        BoxShadow(
                          color: item['renk'].withOpacity(0.4),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 15,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            item['kaynak'],
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.amber.shade300,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1,
                            ),
                          ),
                        ),
                        const SizedBox(height: 30),
                        Text(
                          item['metin'],
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            height: 1.6,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 25),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 15,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: Text(
                            item['anlam'],
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 15,
                              color: Colors.white.withOpacity(0.9),
                              height: 1.5,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              dualarVeAyetler.length,
              (index) => Container(
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: _currentPage == index ? 30 : 8,
                height: 8,
                decoration: BoxDecoration(
                  color: _currentPage == index
                      ? Colors.amber.shade300
                      : Colors.white.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              'Kaydırarak diğer duaları görüntüle',
              style: TextStyle(
                fontSize: 14,
                color: Colors.white.withOpacity(0.6),
              ),
            ),
          ),
          const SizedBox(height: 30),
        ],
      ),
    );
  }
}

// Zikirmatik Sayfası - SQLite ile
class ZikirmatikSayfa extends StatefulWidget {
  const ZikirmatikSayfa({super.key});

  @override
  State<ZikirmatikSayfa> createState() => _ZikirmatikSayfaState();
}

class _ZikirmatikSayfaState extends State<ZikirmatikSayfa> {
  String? secilenKategori;
  String? secilenZikir;

  final Map<String, List<Map<String, String>>> zikirler = {
    '🌸 Günlük ve Genel Zikirler': [
      {
        'zikir': 'Subhanallah',
        'aciklama': 'Allah\'ı her türlü eksiklikten tenzih ederim',
      },
      {'zikir': 'Elhamdülillah', 'aciklama': 'Hamd Allah\'a mahsustur'},
      {'zikir': 'Allahu Ekber', 'aciklama': 'Allah en büyüktür'},
      {
        'zikir': 'La ilahe illallah',
        'aciklama': 'Allah\'tan başka ilah yoktur',
      },
      {'zikir': 'Estağfirullah', 'aciklama': 'Allah\'tan af diliyorum'},
    ],
    '🤍 Huzur ve Sükûnet İçin': [
      {
        'zikir': 'Hasbiyallahu la ilahe illa Hu',
        'aciklama': 'Allah bana yeter, O\'ndan başka ilah yoktur',
      },
      {
        'zikir': 'La havle ve la kuvvete illa billah',
        'aciklama': 'Güç ve kuvvet ancak Allah\'tandır',
      },
      {
        'zikir': 'Allahümme salli ala seyyidina Muhammed',
        'aciklama': 'Allah\'ım efendimiz Muhammed\'e salat eyle',
      },
    ],
    '🌙 Af ve Tevbe İçin': [
      {
        'zikir': 'Estağfirullah el-azîm ve etûbü ileyh',
        'aciklama': 'Azîm olan Allah\'tan mağfiret diler, O\'na tevbe ederim',
      },
      {
        'zikir': 'Rabbiğfir li ve tub aleyye',
        'aciklama': 'Rabbim! Beni bağışla ve tevbemi kabul et',
      },
    ],
    '🌟 Sıkıntı ve Darlık Anlarında': [
      {'zikir': 'Ya Fettah', 'aciklama': 'Ey kapıları açan Allah'},
      {'zikir': 'Ya Rezzak', 'aciklama': 'Ey rızık veren Allah'},
      {'zikir': 'Ya Sabur', 'aciklama': 'Ey sonsuz sabır sahibi Allah'},
    ],
    '🌼 Kısa ama Çok Faziletli': [
      {
        'zikir': 'Subhanallahi ve bi hamdihi',
        'aciklama': 'Allah\'ı tenzih eder, hamd ile överim',
      },
      {
        'zikir': 'Subhanallahil azîm',
        'aciklama': 'Azîm olan Allah\'ı tenzih ederim',
      },
    ],
  };

  @override
  Widget build(BuildContext context) {
    if (secilenZikir != null) {
      return ZikirCekme(
        zikir: secilenZikir!,
        onGeriDon: () {
          setState(() {
            secilenZikir = null;
            secilenKategori = null;
          });
        },
      );
    }

    if (secilenKategori != null) {
      return Scaffold(
        backgroundColor: const Color(0xFF0f0f1e),
        appBar: AppBar(
          title: Text(secilenKategori!),
          backgroundColor: const Color(0xFF1a1a2e),
          foregroundColor: Colors.white,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              setState(() {
                secilenKategori = null;
              });
            },
          ),
        ),
        body: ListView.builder(
          padding: const EdgeInsets.all(20),
          itemCount: zikirler[secilenKategori]!.length,
          itemBuilder: (context, index) {
            final zikir = zikirler[secilenKategori]![index];
            return Container(
              margin: const EdgeInsets.only(bottom: 15),
              child: InkWell(
                onTap: () {
                  setState(() {
                    secilenZikir = zikir['zikir'];
                  });
                },
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Colors.purple.shade600, Colors.purple.shade800],
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.purple.withOpacity(0.3),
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
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.spa,
                          color: Colors.white,
                          size: 30,
                        ),
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              zikir['zikir']!,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              zikir['aciklama']!,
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
              ),
            );
          },
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFF0f0f1e),
      appBar: AppBar(
        title: const Text(
          'Zikirmatik',
          style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1),
        ),
        backgroundColor: const Color(0xFF1a1a2e),
        foregroundColor: Colors.white,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: zikirler.keys.length,
        itemBuilder: (context, index) {
          final kategori = zikirler.keys.elementAt(index);
          final zikirSayisi = zikirler[kategori]!.length;

          return Container(
            margin: const EdgeInsets.only(bottom: 15),
            child: InkWell(
              onTap: () {
                setState(() {
                  secilenKategori = kategori;
                });
              },
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [const Color(0xFF16213e), const Color(0xFF0f3460)],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.1),
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Colors.purple.shade400,
                            Colors.purple.shade600,
                          ],
                        ),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: const Icon(
                        Icons.category,
                        color: Colors.white,
                        size: 30,
                      ),
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            kategori,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            '$zikirSayisi zikir',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.white.withOpacity(0.7),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.arrow_forward_ios,
                      color: Colors.white.withOpacity(0.5),
                      size: 18,
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// Zikir Çekme Ekranı - SQLite ile
class ZikirCekme extends StatefulWidget {
  final String zikir;
  final VoidCallback onGeriDon;

  const ZikirCekme({super.key, required this.zikir, required this.onGeriDon});

  @override
  State<ZikirCekme> createState() => _ZikirCekmeState();
}

class _ZikirCekmeState extends State<ZikirCekme> with TickerProviderStateMixin {
  int sayac = 0;
  int hedef = 33;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  bool _yukleniyor = true;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _zikirYukle();
  }

  // ✅ ÇÖZÜM 4: Hata yönetimi ekle
  Future<void> _zikirYukle() async {
    try {
      print('📥 Zikir yükleniyor: ${widget.zikir}');
      final data = await DatabaseHelper.instance.zikirGetir(widget.zikir);

      if (mounted) {
        setState(() {
          sayac = data['sayac']!;
          hedef = data['hedef']!;
          _yukleniyor = false;
        });
        print('✅ Zikir yüklendi: $sayac/$hedef');
      }
    } catch (e) {
      print('❌ Zikir yükleme hatası: $e');
      if (mounted) {
        setState(() {
          _yukleniyor = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Zikir yüklenirken hata: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();

    // ✅ ÇÖZÜM 5: Son kez kaydet (async olmadan)
    _sonKayit();
    super.dispose();
  }

  // Dispose sırasında async işlem yapamayız, o yüzden ayrı method
  void _sonKayit() {
    DatabaseHelper.instance
        .zikirKaydet(widget.zikir, sayac, hedef)
        .then((_) {
          print('✅ Zikir kaydedildi (dispose): ${widget.zikir}');
        })
        .catchError((e) {
          print('❌ Son kayıt hatası: $e');
        });
  }

  void _arttir() {
    HapticFeedback.lightImpact();
    setState(() {
      sayac++;
    });
    _pulseController.forward().then((_) => _pulseController.reverse());

    // ✅ ÇÖZÜM 6: Her 5 artışta bir kaydet VE hataları yakala
    if (sayac % 5 == 0) {
      DatabaseHelper.instance
          .zikirKaydet(widget.zikir, sayac, hedef)
          .catchError((e) {
            print('❌ Zikir kaydetme hatası: $e');
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Kayıt hatası: $e'),
                  backgroundColor: Colors.red,
                  duration: const Duration(milliseconds: 1500),
                ),
              );
            }
          });
    }
  }

  void _sifirla() {
    setState(() {
      sayac = 0;
    });

    // ✅ ÇÖZÜM 7: Hata yönetimi ile kaydet
    DatabaseHelper.instance
        .zikirKaydet(widget.zikir, 0, hedef)
        .then((_) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Sayaç sıfırlandı'),
                backgroundColor: Colors.orange,
                duration: Duration(milliseconds: 1000),
              ),
            );
          }
        })
        .catchError((e) {
          print('❌ Sıfırlama kaydetme hatası: $e');
        });
  }

  @override
  Widget build(BuildContext context) {
    if (_yukleniyor) {
      return Scaffold(
        backgroundColor: const Color(0xFF0f0f1e),
        body: Center(
          child: CircularProgressIndicator(color: Colors.amber.shade300),
        ),
      );
    }

    double ilerleme = sayac / hedef;
    if (ilerleme > 1.0) ilerleme = 1.0;

    return Scaffold(
      backgroundColor: const Color(0xFF0f0f1e),
      appBar: AppBar(
        title: Text(widget.zikir),
        backgroundColor: const Color(0xFF1a1a2e),
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: widget.onGeriDon,
        ),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _sifirla),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [const Color(0xFF1a1a2e), const Color(0xFF0f0f1e)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 30),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.purple.shade700, Colors.purple.shade900],
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        Column(
                          children: [
                            const Text(
                              'Hedef',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.white70,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              '$hedef',
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                        Container(height: 50, width: 1, color: Colors.white30),
                        Column(
                          children: [
                            const Text(
                              'Kalan',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.white70,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              '${hedef - sayac}',
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: ilerleme,
                        minHeight: 10,
                        backgroundColor: Colors.white.withOpacity(0.2),
                        valueColor: AlwaysStoppedAnimation<Color>(
                          Colors.amber.shade300,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),
              ScaleTransition(
                scale: _pulseAnimation,
                child: GestureDetector(
                  onTap: _arttir,
                  child: Container(
                    height: 180,
                    width: 180,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Colors.amber.shade300, Colors.orange.shade400],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.amber.withOpacity(0.5),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Text(
                        '$sayac',
                        style: const TextStyle(
                          fontSize: 48,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 30),
              Text(
                'Dokunarak zikri artır',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.white.withOpacity(0.7),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Oruç Takvimi - SQLite ile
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
  late List<bool> localListe;

  @override
  void initState() {
    super.initState();
    localListe = List.from(widget.orucTakip);
    print('📅 Oruç takvimi açıldı');
  }

  // ✅ ÇÖZÜM 8: Hata yönetimi ekle
  Future<void> _orucGuncelle(int gun, bool tutuldu) async {
    try {
      await DatabaseHelper.instance.orucKaydet(gun + 1, tutuldu);
      print('✅ Oruç güncellendi: Gün ${gun + 1}');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              tutuldu ? 'Gün ${gun + 1} işaretlendi ✓' : 'İşaret kaldırıldı',
            ),
            backgroundColor: tutuldu ? Colors.green : Colors.orange,
            duration: const Duration(milliseconds: 800),
          ),
        );
      }
    } catch (e) {
      print('❌ Oruç güncelleme hatası: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Güncelleme hatası: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    int tutulanGun = localListe.where((e) => e).length;

    return Scaffold(
      backgroundColor: const Color(0xFF0f0f1e),
      appBar: AppBar(
        title: const Text('Oruç Takvimi'),
        backgroundColor: const Color(0xFF1a1a2e),
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          const SizedBox(height: 20),
          Text(
            '$tutulanGun / 30 gün tutuldu',
            style: TextStyle(
              fontSize: 18,
              color: Colors.amber.shade300,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(20),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 5,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
              ),
              itemCount: 30,
              itemBuilder: (context, index) {
                bool isSelected = localListe[index];

                return GestureDetector(
                  onTap: () {
                    setState(() {
                      localListe[index] = !localListe[index];
                      widget.onUpdate(localListe);
                    });
                    // ✅ ÇÖZÜM 9: await yerine then kullan (setState içinde)
                    _orucGuncelle(index, localListe[index]);
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: isSelected
                          ? Colors.green.shade600
                          : const Color(0xFF16213e),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: index + 1 == widget.bugunGun
                            ? Colors.amber
                            : Colors.transparent,
                        width: 2,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        '${index + 1}',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: isSelected ? Colors.white : Colors.white70,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
