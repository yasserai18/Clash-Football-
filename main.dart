import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

void main() {
  runApp(const FootballClashApp());
}

String formatNum(num n) {
  final double val = n.toDouble();
  if (val.abs() <= 9999) {
    return val.round().toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]},',
    );
  }
  if (val.abs() < 1000000) {
    final double k = (val / 100).floor() / 10.0;
    return k % 1 == 0 ? '${k.toInt()}k' : '${k.toStringAsFixed(1)}k';
  }
  final double m = (val / 100000).floor() / 10.0;
  return m % 1 == 0 ? '${m.toInt()}M' : '${m.toStringAsFixed(1)}M';
}

int getXpRequiredForLevel(int level) => level * 1000;

class CountryItem {
  final String flag;
  final String ar;
  final String en;
  const CountryItem(this.flag, this.ar, this.en);
}

const List<CountryItem> kCountries = [
  CountryItem('🇩🇿', 'الجزائر', 'Algeria'),
  CountryItem('🇸🇦', 'السعودية', 'Saudi Arabia'),
  CountryItem('🇪🇬', 'مصر', 'Egypt'),
  CountryItem('🇲🇦', 'المغرب', 'Morocco'),
  CountryItem('🇹🇳', 'تونس', 'Tunisia'),
  CountryItem('🇦🇪', 'الإمارات', 'UAE'),
  CountryItem('🇶🇦', 'قطر', 'Qatar'),
  CountryItem('🇮🇶', 'العراق', 'Iraq'),
  CountryItem('🇯🇴', 'الأردن', 'Jordan'),
  CountryItem('🇪🇸', 'إسبانيا', 'Spain'),
  CountryItem('🇫🇷', 'فرنسا', 'France'),
  CountryItem('🇧🇷', 'البرازيل', 'Brazil'),
  CountryItem('🇦🇷', 'الأرجنتين', 'Argentina'),
];

class ZoneData {
  final int index;
  int homeInf;
  int awayInf;
  int secondsLeft;
  bool finished;
  String? goalBy;

  ZoneData({
    required this.index,
    required this.homeInf,
    required this.awayInf,
    this.secondsLeft = 120,
    this.finished = false,
    this.goalBy,
  });
}

class SquadPlayer {
  final int id;
  final String nameAr;
  final String nameEn;
  final String flag;
  int level;
  int influence;
  int goals;
  int trainBars;

  SquadPlayer({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.flag,
    required this.level,
    required this.influence,
    required this.goals,
    required this.trainBars,
  });
}

class PredictionMatch {
  final String id;
  final String day;
  final String homeAr;
  final String homeEn;
  final String awayAr;
  final String awayEn;
  final int homeInf;
  final int awayInf;
  final String time;
  String? pick;
  String? actualResult;
  bool settled;

  PredictionMatch({
    required this.id,
    required this.day,
    required this.homeAr,
    required this.homeEn,
    required this.awayAr,
    required this.awayEn,
    required this.homeInf,
    required this.awayInf,
    required this.time,
    this.pick,
    this.actualResult,
    this.settled = false,
  });
}

class LeagueClub {
  final String nameAr;
  final String nameEn;
  int played;
  int won;
  int drawn;
  int lost;
  int pts;
  final bool isUser;

  LeagueClub({
    required this.nameAr,
    required this.nameEn,
    required this.played,
    required this.won,
    required this.drawn,
    required this.lost,
    required this.pts,
    this.isUser = false,
  });
}

class ChatMsg {
  final String sender;
  final String text;
  final String time;
  final bool isMe;

  ChatMsg({
    required this.sender,
    required this.text,
    required this.time,
    this.isMe = false,
  });
}

class FootballClashApp extends StatefulWidget {
  const FootballClashApp({super.key});

  @override
  State<FootballClashApp> createState() => _FootballClashAppState();
}
final GlobalKey<ScaffoldMessengerState> _messengerKey =
    GlobalKey<ScaffoldMessengerState>();
class _FootballClashAppState extends State<FootballClashApp> {
  String lang = 'ar';
  bool isRegistered = false;
  int currentTab = 0;

  String playerName = 'كابتن التراس';
  String clubName = 'مولودية الجزائر';
  CountryItem selectedCountry = kCountries[0];

  int cash = 15000;
  int gold = 650;
  int energy = 100;
  int maxEnergy = 100;
  int level = 1;
  int xp = 250;
  int totalInfluence = 142500;
  int trainMultiplier = 1;

  String opponentAr = 'اتحاد العاصمة';
  String opponentEn = 'USM Alger';
  int homeScore = 0;
  int awayScore = 0;
  int activeClockZoneIndex = 0;
  int selectedZoneIndex = 0;
  late List<ZoneData> zones;
  Timer? _matchTimer;
  Timer? _energyTimer;

  late List<SquadPlayer> squad;
  late List<PredictionMatch> predictions;
  late List<LeagueClub> leagueTable;
  late List<ChatMsg> chatMessages;

  bool get isAr => lang == 'ar';
  String t(String ar, String en) => isAr ? ar : en;

  @override
  void initState() {
    super.initState();
    _initGameData();
    _startTimers();
  }

  @override
  void dispose() {
    _matchTimer?.cancel();
    _energyTimer?.cancel();
    super.dispose();
  }

  void _initGameData() {
    final rng = Random();
    zones = List.generate(11, (i) {
      return ZoneData(
        index: i + 1,
        homeInf: 1200 + rng.nextInt(900),
        awayInf: 1100 + rng.nextInt(1000),
        secondsLeft: 120,
      );
    });

    final namesAr = [
      'يوسف بلايلي',
      'بغداد بونجاح',
      'رياض محرز',
      'إسماعيل بن ناصر',
      'رامي بن سبعيني',
      'عيسى ماندي',
      'سفيان فيغولي',
      'إسلام سليماني',
      'أمين غويري',
      'حسام عوار',
      'فارس شايبي',
      'محمد عمورة',
      'ريان آيت نوري',
      'يوسف عطال',
      'أنتوني ماندريا',
      'نبيل بن طالب',
      'هشام بوداوي',
      'آدم زرقان',
      'سعيد بن رحمة',
      'ياسين براهيمي',
      'عبد القادر بدران',
      'زين الدين بلعيد',
    ];
    final namesEn = [
      'Y. Belaili',
      'B. Bounedjah',
      'R. Mahrez',
      'I. Bennacer',
      'R. Bensebaini',
      'A. Mandi',
      'S. Feghouli',
      'I. Slimani',
      'A. Gouiri',
      'H. Aouar',
      'F. Chaibi',
      'M. Amoura',
      'R. Ait-Nouri',
      'Y. Atal',
      'A. Mandrea',
      'N. Bentaleb',
      'H. Boudaoui',
      'A. Zorgane',
      'S. Benrahma',
      'Y. Brahimi',
      'A. Bedrane',
      'Z. Belaid',
    ];

    squad = List.generate(22, (i) {
      return SquadPlayer(
        id: i + 1,
        nameAr: namesAr[i],
        nameEn: namesEn[i],
        flag: kCountries[i % 5].flag,
        level: 3 + (i % 6),
        influence: 4500 + (22 - i) * 380,
        goals: i < 8 ? (12 - i) : (i % 3),
        trainBars: (i % 5) + 1,
      );
    });

    predictions = [
      PredictionMatch(
        id: 'p1',
        day: 'yesterday',
        homeAr: 'ريال مدريد',
        homeEn: 'Real Madrid',
        awayAr: 'برشلونة',
        awayEn: 'Barcelona',
        homeInf: 94200,
        awayInf: 91800,
        time: 'FT',
        pick: '1',
        actualResult: '1',
        settled: true,
      ),
      PredictionMatch(
        id: 'p2',
        day: 'today',
        homeAr: 'مولودية الجزائر',
        homeEn: 'MC Alger',
        awayAr: 'شباب بلوزداد',
        awayEn: 'CR Belouizdad',
        homeInf: 48500,
        awayInf: 46100,
        time: '20:00',
      ),
      PredictionMatch(
        id: 'p3',
        day: 'today',
        homeAr: 'الهلال السعودي',
        homeEn: 'Al-Hilal',
        awayAr: 'النصر السعودي',
        awayEn: 'Al-Nassr',
        homeInf: 88400,
        awayInf: 87900,
        time: '21:30',
      ),
      PredictionMatch(
        id: 'p4',
        day: 'tomorrow',
        homeAr: 'الرجاء البيضاوي',
        homeEn: 'Raja CA',
        awayAr: 'الترجي التونسي',
        awayEn: 'ES Tunis',
        homeInf: 52000,
        awayInf: 53400,
        time: '19:00',
      ),
    ];

    leagueTable = [
      LeagueClub(
        nameAr: clubName,
        nameEn: clubName,
        played: 14,
        won: 10,
        drawn: 2,
        lost: 2,
        pts: 32,
        isUser: true,
      ),
      LeagueClub(
        nameAr: 'اتحاد العاصمة',
        nameEn: 'USM Alger',
        played: 14,
        won: 9,
        drawn: 3,
        lost: 2,
        pts: 30,
      ),
      LeagueClub(
        nameAr: 'شباب بلوزداد',
        nameEn: 'CR Belouizdad',
        played: 14,
        won: 8,
        drawn: 4,
        lost: 2,
        pts: 28,
      ),
      LeagueClub(
        nameAr: 'وفاق سطيف',
        nameEn: 'ES Setif',
        played: 14,
        won: 7,
        drawn: 4,
        lost: 3,
        pts: 25,
      ),
      LeagueClub(
        nameAr: 'شبيبة القبائل',
        nameEn: 'JS Kabylie',
        played: 14,
        won: 6,
        drawn: 4,
        lost: 4,
        pts: 22,
      ),
      LeagueClub(
        nameAr: 'شباب قسنطينة',
        nameEn: 'CS Constantine',
        played: 14,
        won: 5,
        drawn: 3,
        lost: 6,
        pts: 18,
      ),
    ];

    chatMessages = [
      ChatMsg(
        sender: 'أمين_DZ',
        text: 'يا شباب ركزوا على المنطقة 1 و 2 في الديربي!',
        time: '19:10',
      ),
      ChatMsg(
        sender: 'سفيان_16',
        text: 'جاهز بطاقتي الكاملة، هيا بنا للفوز 🔥',
        time: '19:12',
      ),
    ];
  }

  void _startTimers() {
    _matchTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!isRegistered) return;
      setState(() {
        if (activeClockZoneIndex < zones.length) {
          final currentZone = zones[activeClockZoneIndex];
          if (!currentZone.finished) {
            if (Random().nextDouble() < 0.35) {
              currentZone.awayInf += 65 + Random().nextInt(90);
            }
            if (currentZone.secondsLeft > 0) {
              currentZone.secondsLeft--;
            } else {
              _finishZone(currentZone);
              if (activeClockZoneIndex < 10) {
                activeClockZoneIndex++;
              }
            }
          }
        }
      });
    });

    _energyTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!isRegistered) return;
      if (energy < maxEnergy) {
        setState(() {
          energy = min(maxEnergy, energy + 2);
        });
      }
    });
  }

  void _finishZone(ZoneData z) {
    z.finished = true;
    final total = z.homeInf + z.awayInf;
    if (total > 0) {
      final homeProb = z.homeInf / total;
      final roll = Random().nextDouble();
      if (roll < homeProb * 0.65) {
        z.goalBy = 'home';
        homeScore++;
      } else if (roll > 1 - ((1 - homeProb) * 0.65)) {
        z.goalBy = 'away';
        awayScore++;
      }
    }
  }

  void _gainXp(int amount) {
    xp += amount;
    while (xp >= getXpRequiredForLevel(level)) {
      xp -= getXpRequiredForLevel(level);
      level++;
      energy = maxEnergy;
    }
  }
void _showSnack(String msg, {Color color = const Color(0xFFF97316)}) {
  final messenger = _messengerKey.currentState;
  if (messenger == null) return;
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      content: Text(
        msg,
        style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
      ),
      backgroundColor: color,
      duration: const Duration(seconds: 2),
      behavior: SnackBarBehavior.floating,
    ),
  );
}
  
            fontWeight:
      ),
    );
  }

  void _openShopModal() {
    final goldPacks = [
      {'price': '\$1', 'amount': 120},
      {'price': '\$5', 'amount': 650},
      {'price': '\$10', 'amount': 1400},
      {'price': '\$20', 'amount': 3000},
      {'price': '\$100', 'amount': 16500},
    ];
    final cashPacks = [
      {'price': '\$1', 'amount': 50000},
      {'price': '\$5', 'amount': 300000},
      {'price': '\$10', 'amount': 700000},
      {'price': '\$20', 'amount': 1600000},
      {'price': '\$100', 'amount': 10000000},
    ];

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Directionality(
              textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
              child: Dialog(
                backgroundColor: const Color(0xFF141923),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: const BorderSide(color: Color(0xFFF59E0B), width: 1.5),
                ),
                child: Container(
                  constraints: const BoxConstraints(
                    maxHeight: 600,
                    maxWidth: 420,
                  ),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.storefront,
                                color: Color(0xFFF59E0B),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                t('متجر FOOTBALL CLASH', 'FOOTBALL CLASH SHOP'),
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                          IconButton(
                            onPressed: () => Navigator.of(ctx).pop(),
                            icon: const Icon(
                              Icons.close,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          vertical: 8,
                          horizontal: 12,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black38,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            Text(
                              '💵 ${formatNum(cash)}',
                              style: const TextStyle(
                                color: Color(0xFF22C55E),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              '🪙 ${formatNum(gold)}',
                              style: const TextStyle(
                                color: Color(0xFFF59E0B),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Expanded(
                        child: SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                t(
                                  '🪙 باقات الذهب (5 عروض)',
                                  '🪙 Gold Packs (5 Offers)',
                                ),
                                style: const TextStyle(
                                  color: Color(0xFFF59E0B),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              ...goldPacks.map(
                                (p) => _shopOfferTile(
                                  icon: '🪙',
                                  title:
                                      '+${formatNum(p['amount'] as int)} ${t('ذهب', 'Gold')}',
                                  price: p['price'] as String,
                                  accent: const Color(0xFFF59E0B),
                                  onBuy: () {
                                    setState(() => gold += p['amount'] as int);
                                    setModalState(() {});
                                    _showSnack(
                                      t(
                                        'تم شراء الذهب بنجاح!',
                                        'Gold purchased!',
                                      ),
                                      color: const Color(0xFFD97706),
                                    );
                                  },
                                ),
                              ),
                              const SizedBox(height: 14),
                              Text(
                                t(
                                  '💵 باقات الكاش (5 عروض)',
                                  '💵 Cash Packs (5 Offers)',
                                ),
                                style: const TextStyle(
                                  color: Color(0xFF22C55E),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              ...cashPacks.map(
                                (p) => _shopOfferTile(
                                  icon: '💵',
                                  title:
                                      '+${formatNum(p['amount'] as int)} ${t('كاش', 'Cash')}',
                                  price: p['price'] as String,
                                  accent: const Color(0xFF22C55E),
                                  onBuy: () {
                                    setState(() => cash += p['amount'] as int);
                                    setModalState(() {});
                                    _showSnack(
                                      t(
                                        'تم شراء الكاش بنجاح!',
                                        'Cash purchased!',
                                      ),
                                      color: const Color(0xFF16A34A),
                                    );
                                  },
                                ),
                              ),
                              const SizedBox(height: 16),
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFF1E293B),
                                      Color(0xFF0F172A),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: const Color(0xFFF97316),
                                  ),
                                ),
                                child: Column(
                                  children: [
                                    Text(
                                      t(
                                        'تحويل الذهب إلى كاش (100 ذهب = 1M كاش)',
                                        'Exchange Gold for Cash (100 Gold = 1M Cash)',
                                      ),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    SizedBox(
                                      width: double.infinity,
                                      child: ElevatedButton(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: const Color(
                                            0xFFF97316,
                                          ),
                                          foregroundColor: Colors.white,
                                        ),
                                        onPressed: () {
                                          if (gold >= 100) {
                                            setState(() {
                                              gold -= 100;
                                              cash += 1000000;
                                            });
                                            setModalState(() {});
                                            _showSnack(
                                              t(
                                                'تم تحويل 100 ذهب إلى 1M كاش!',
                                                'Exchanged 100 Gold for 1M Cash!',
                                              ),
                                            );
                                          } else {
                                            _showSnack(
                                              t(
                                                'رصيد الذهب غير كافٍ (تحتاج 100)',
                                                'Not enough Gold (need 100)',
                                              ),
                                              color: Colors.redAccent,
                                            );
                                          }
                                        },
                                        child: Text(
                                          t(
                                            'شراء 1M 💵 مقابل 100 🪙',
                                            'Buy 1M 💵 for 100 🪙',
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _shopOfferTile({
    required String icon,
    required String title,
    required String price,
    required Color accent,
    required VoidCallback onBuy,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF1E2532),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: accent.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '$icon  $title',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: accent,
              foregroundColor: Colors.black,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              minimumSize: Size.zero,
            ),
            onPressed: onBuy,
            child: Text(
              price,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'FOOTBALL CLASH',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0B0F17),
        primaryColor: const Color(0xFFF97316),
      ),
      home: Directionality(
        textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
        child: isRegistered
            ? _buildMainScaffold()
            : _buildSplashRegisterScreen(),
      ),
    );
  }

  Widget _buildSplashRegisterScreen() {
    final nameController = TextEditingController(text: playerName);
    final clubController = TextEditingController(text: clubName);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Align(
                alignment: isAr ? Alignment.centerLeft : Alignment.centerRight,
                child: OutlinedButton.icon(
                  onPressed: () => setState(() => lang = isAr ? 'en' : 'ar'),
                  icon: const Icon(
                    Icons.language,
                    size: 18,
                    color: Color(0xFFF97316),
                  ),
                  label: Text(
                    isAr ? 'EN' : 'عربي',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: [Color(0xFFF97316), Color(0xFFF59E0B)],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFF97316).withValues(alpha: 0.45),
                      blurRadius: 25,
                    ),
                  ],
                ),
                child: const Icon(Icons.shield, size: 64, color: Colors.white),
              ),
              const SizedBox(height: 16),
              const Text(
                'FOOTBALL CLASH',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.5,
                  color: Colors.white,
                ),
              ),
              Text(
                t(
                  'اللعبة الاجتماعية الجماعية لكرة القدم',
                  'Social Multiplayer Football Game',
                ),
                style: const TextStyle(color: Colors.white70, fontSize: 13),
              ),
              const SizedBox(height: 28),
              TextField(
                controller: nameController,
                decoration: InputDecoration(
                  labelText: t('اسم اللاعب', 'Player Name'),
                  filled: true,
                  fillColor: const Color(0xFF141923),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: clubController,
                decoration: InputDecoration(
                  labelText: t('اسم النادي', 'Club Name'),
                  filled: true,
                  fillColor: const Color(0xFF141923),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<CountryItem>(
                initialValue: selectedCountry,
                dropdownColor: const Color(0xFF141923),
                decoration: InputDecoration(
                  labelText: t('الدولة', 'Country'),
                  filled: true,
                  fillColor: const Color(0xFF141923),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                items: kCountries.map((c) {
                  return DropdownMenuItem(
                    value: c,
                    child: Text('${c.flag}  ${isAr ? c.ar : c.en}'),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val != null) setState(() => selectedCountry = val);
                },
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFF97316),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: () {
                    setState(() {
                      playerName = nameController.text.trim().isEmpty
                          ? 'Captain'
                          : nameController.text.trim();
                      clubName = clubController.text.trim().isEmpty
                          ? 'FC Clash'
                          : clubController.text.trim();
                      leagueTable[0] = LeagueClub(
                        nameAr: clubName,
                        nameEn: clubName,
                        played: 14,
                        won: 10,
                        drawn: 2,
                        lost: 2,
                        pts: 32,
                        isUser: true,
                      );
                      isRegistered = true;
                    });
                  },
                  child: Text(
                    t('دخول الملعب ⚽', 'Enter Stadium ⚽'),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMainScaffold() {
    final screens = [
      _buildHomeScreen(),
      _buildTrainingScreen(),
      _buildMatchesScreen(),
      _buildCompetitionsScreen(),
      _buildTeamScreen(),
      _buildAccountScreen(),
    ];

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _buildTopHud(),
            Expanded(child: screens[currentTab]),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentTab,
        onTap: (idx) => setState(() => currentTab = idx),
        type: BottomNavigationBarType.fixed,
        backgroundColor: const Color(0xFF111622),
        selectedItemColor: const Color(0xFFF97316),
        unselectedItemColor: Colors.white54,
        selectedFontSize: 11,
        unselectedFontSize: 10,
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.home),
            label: t('الرئيسية', 'Home'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.fitness_center),
            label: t('التدريب', 'Training'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.sports_soccer),
            label: t('المباريات', 'Matches'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.emoji_events),
            label: t('المسابقات', 'Leagues'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.groups),
            label: t('الفريق', 'Squad'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.person),
            label: t('الحساب', 'Account'),
          ),
        ],
      ),
    );
  }

  Widget _buildTopHud() {
    final reqXp = getXpRequiredForLevel(level);
    final xpProgress = (xp / reqXp).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: const BoxDecoration(
        color: Color(0xFF141923),
        border: Border(bottom: BorderSide(color: Colors.white12)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.shield, color: Color(0xFFF97316), size: 22),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '${selectedCountry.flag} $playerName',
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ),
              InkWell(
                onTap: _openShopModal,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black38,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: const Color(0xFFF59E0B).withValues(alpha: 0.5),
                    ),
                  ),
                  child: Row(
                    children: [
                      Text(
                        '💵 ${formatNum(cash)}',
                        style: const TextStyle(
                          color: Color(0xFF22C55E),
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '🪙 ${formatNum(gold)}',
                        style: const TextStyle(
                          color: Color(0xFFF59E0B),
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Icon(
                        Icons.add_circle,
                        color: Color(0xFFF97316),
                        size: 16,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 6),
              InkWell(
                onTap: () => setState(() => lang = isAr ? 'en' : 'ar'),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E293B),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    isAr ? 'EN' : 'عربي',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFF97316),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Text(
                '⚡ $energy/$maxEnergy',
                style: const TextStyle(
                  color: Color(0xFF38BDF8),
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'LVL $level',
                style: const TextStyle(
                  color: Color(0xFFF97316),
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: xpProgress,
                    minHeight: 7,
                    backgroundColor: Colors.white12,
                    color: const Color(0xFFF97316),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                '${formatNum(xp)}/${formatNum(reqXp)} XP',
                style: const TextStyle(fontSize: 10, color: Colors.white70),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHomeScreen() {
    final chatController = TextEditingController();

    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFF141923),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.white10),
          ),
          child: Column(
            children: [
              Text(
                t('نتيجة المباراة السابقة', 'Previous Match Result'),
                style: const TextStyle(color: Colors.white70, fontSize: 12),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Text(
                    clubName,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF22C55E).withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Text(
                      '3 - 1',
                      style: TextStyle(
                        color: Color(0xFF22C55E),
                        fontWeight: FontWeight.w900,
                        fontSize: 18,
                      ),
                    ),
                  ),
                  Text(
                    t('وفاق سطيف', 'ES Setif'),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF1E293B), Color(0xFF141923)],
            ),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: const Color(0xFFF97316).withValues(alpha: 0.5),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    t('المباراة الجارية الآن 🔴', 'Live Match Now 🔴'),
                    style: const TextStyle(
                      color: Color(0xFFF97316),
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$clubName vs ${isAr ? opponentAr : opponentEn}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    '${t('النتيجة:', 'Score:')} $homeScore - $awayScore',
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFF97316),
                ),
                onPressed: () => setState(() => currentTab = 2),
                child: Text(
                  t('لعب ⚽', 'Play ⚽'),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Text(
          t('💬 دردشة الفريق', '💬 Team Chat'),
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
        ),
        const SizedBox(height: 8),
        Container(
          height: 230,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: const Color(0xFF141923),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.white10),
          ),
          child: Column(
            children: [
              Expanded(
                child: ListView.builder(
                  itemCount: chatMessages.length,
                  itemBuilder: (_, i) {
                    final m = chatMessages[i];
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          Text(
                            '${m.sender}: ',
                            style: TextStyle(
                              color: m.isMe
                                  ? const Color(0xFFF97316)
                                  : const Color(0xFF38BDF8),
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                          Expanded(
                            child: Text(
                              m.text,
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                          Text(
                            m.time,
                            style: const TextStyle(
                              fontSize: 10,
                              color: Colors.white38,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: chatController,
                      style: const TextStyle(fontSize: 13),
                      decoration: InputDecoration(
                        hintText: t(
                          'اكتب رسالة لفريقك...',
                          'Write to your team...',
                        ),
                        isDense: true,
                        filled: true,
                        fillColor: Colors.black26,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.send, color: Color(0xFFF97316)),
                    onPressed: () {
                      final txt = chatController.text.trim();
                      if (txt.isEmpty) return;
                      setState(() {
                        chatMessages.add(
                          ChatMsg(
                            sender: playerName,
                            text: txt,
                            time: 'Now',
                            isMe: true,
                          ),
                        );
                      });
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTrainingScreen() {
    final cost = 1000 * trainMultiplier;
    final xpGain = 1000 * trainMultiplier;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            t('🏋️ مدربوك', '🏋️ Your Coach'),
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF141923),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: Color(0xFFF97316).withValues(alpha: 0.5),
              ),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Color(0xFFF97316).withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.sports,
                        size: 36,
                        color: Color(0xFFF97316),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            t('المدرب الرئيسي', 'Head Coach'),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${t('المستوى:', 'Level:')} 1  •  +${formatNum(xpGain)} XP',
                            style: const TextStyle(
                              color: Color(0xFFF59E0B),
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF22C55E),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () {
                          if (cash >= cost) {
                            setState(() {
                              cash -= cost;
                              totalInfluence += xpGain;
                              _gainXp(xpGain);
                            });
                            _showSnack(
                              '${t('تدريب ناجح!', 'Trained!')} +${formatNum(xpGain)} XP',
                              color: const Color(0xFF16A34A),
                            );
                          } else {
                            _showSnack(
                              t('لا يوجد كاش كافٍ!', 'Not enough Cash!'),
                              color: Colors.redAccent,
                            );
                          }
                        },
                        child: Text(
                          '${t('تدرب', 'Train')} (${formatNum(cost)} 💵)',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 1,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFF97316),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () {
                          setState(() {
                            if (trainMultiplier == 1) {
                              trainMultiplier = 3;
                            } else if (trainMultiplier == 3) {
                              trainMultiplier = 5;
                            } else {
                              trainMultiplier = 1;
                            }
                          });
                        },
                        child: Text(
                          'x$trainMultiplier',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMatchesScreen() {
    final z = zones[selectedZoneIndex];
    final total = max(1, z.homeInf + z.awayInf);
    final homePct = ((z.homeInf / total) * 100).round();

    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
            decoration: BoxDecoration(
              color: const Color(0xFF141923),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  clubName,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                Text(
                  '$homeScore  :  $awayScore',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFFF97316),
                  ),
                ),
                Text(
                  isAr ? opponentAr : opponentEn,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Directionality(
            textDirection: TextDirection.ltr,
            child: SizedBox(
              height: 92,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: 11,
                itemBuilder: (_, i) {
                  final zone = zones[i];
                  final isSelected = i == selectedZoneIndex;
                  final isClockActive =
                      i == activeClockZoneIndex && !zone.finished;
                  final mins = (zone.secondsLeft ~/ 60).toString().padLeft(
                    2,
                    '0',
                  );
                  final secs = (zone.secondsLeft % 60).toString().padLeft(
                    2,
                    '0',
                  );

                  return GestureDetector(
                    onTap: () => setState(() => selectedZoneIndex = i),
                    child: Container(
                      width: 64,
                      margin: const EdgeInsets.only(right: 6),
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? const Color(0xFF1E293B)
                            : const Color(0xFF141923),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected
                              ? const Color(0xFFF97316)
                              : (isClockActive
                                    ? const Color(0xFF22C55E)
                                    : Colors.white12),
                          width: isSelected ? 2 : 1,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '#${zone.index}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                          if (zone.finished)
                            Text(
                              zone.goalBy != null ? '⚽' : '✓',
                              style: const TextStyle(fontSize: 16),
                            )
                          else
                            Text(
                              '$mins:$secs',
                              style: TextStyle(
                                fontSize: 11,
                                color: isClockActive
                                    ? const Color(0xFF22C55E)
                                    : Colors.white60,
                              ),
                            ),
                          Text(
                            zone.homeInf >= zone.awayInf ? '▲' : '▼',
                            style: TextStyle(
                              color: zone.homeInf >= zone.awayInf
                                  ? const Color(0xFF22C55E)
                                  : Colors.redAccent,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 14),
          Expanded(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF141923),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white10),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '${t('المنطقة', 'Zone')} ${z.index} ${z.finished ? t('(منتهية)', '(Finished)') : ''}',
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Column(
                        children: [
                          Text(
                            clubName,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.white70,
                            ),
                          ),
                          Text(
                            formatNum(z.homeInf),
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF22C55E),
                            ),
                          ),
                        ],
                      ),
                      Text(
                        '$homePct%',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFF59E0B),
                        ),
                      ),
                      Column(
                        children: [
                          Text(
                            isAr ? opponentAr : opponentEn,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.white70,
                            ),
                          ),
                          Text(
                            formatNum(z.awayInf),
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.redAccent,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  if (!z.finished) ...[
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: energy >= 10
                              ? const Color(0xFFF97316)
                              : Colors.grey.shade800,
                        ),
                        onPressed: () {
                          if (energy >= 10) {
                            setState(() {
                              energy -= 10;
                              final boost = 850 + (level * 250);
                              z.homeInf += boost;
                              totalInfluence += boost;
                              _gainXp(120);
                            });
                          } else {
                            _showSnack(
                              t(
                                'نفدت الطاقة! استخدم التبرع بالذهب بالأسفل',
                                'Out of energy! Use Gold Donate below',
                              ),
                              color: const Color(0xFFD97706),
                            );
                          }
                        },
                        icon: const Icon(Icons.bolt, color: Colors.white),
                        label: Text(
                          t('ضخ التأثير (10 ⚡)', 'Inject Influence (10 ⚡)'),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    if (energy < 10) ...[
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        height: 46,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFF59E0B),
                            foregroundColor: Colors.black,
                          ),
                          onPressed: () {
                            if (gold >= 300) {
                              setState(() {
                                gold -= 300;
                                z.homeInf += 1000000;
                                totalInfluence += 1000000;
                              });
                              _showSnack(
                                t(
                                  'تم التبرع بـ 300 ذهب (+1M تأثير)!',
                                  'Donated 300 Gold (+1M Influence)!',
                                ),
                                color: const Color(0xFFD97706),
                              );
                            } else {
                              _showSnack(
                                t(
                                  'تحتاج 300 ذهب على الأقل!',
                                  'Need at least 300 Gold!',
                                ),
                                color: Colors.redAccent,
                              );
                            }
                          },
                          child: Text(
                            t(
                              '🪙 تبرع بالذهب: +1M ⚡ تأثير (300 G)',
                              '🪙 Donate Gold: +1M ⚡ Influence (300 G)',
                            ),
                            style: const TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ] else
                    Text(
                      z.goalBy == 'home'
                          ? t(
                              '⚽ هدف لصالح فريقك في هذه المنطقة!',
                              '⚽ Goal scored for your team!',
                            )
                          : (z.goalBy == 'away'
                                ? t(
                                    '⚽ هدف للخصم في هذه المنطقة',
                                    '⚽ Goal scored by opponent',
                                  )
                                : t(
                                    'انتهت المنطقة دون أهداف',
                                    'Zone ended with no goals',
                                  )),
                      style: const TextStyle(
                        color: Colors.white70,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompetitionsScreen() {
    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        Text(
          t(
            '🎯 التوقعات (1,000 💵 للمباراة)',
            '🎯 Predictions (1,000 💵 per match)',
          ),
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        ...predictions.map((p) {
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF141923),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white10),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${isAr ? p.homeAr : p.homeEn} (${formatNum(p.homeInf)})',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white10,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        p.time,
                        style: const TextStyle(
                          fontSize: 11,
                          color: Color(0xFFF59E0B),
                        ),
                      ),
                    ),
                    Text(
                      '(${formatNum(p.awayInf)}) ${isAr ? p.awayAr : p.awayEn}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: ['1', 'X', '2'].map((opt) {
                    final selected = p.pick == opt;
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            backgroundColor: selected
                                ? const Color(0xFFF97316)
                                : Colors.black26,
                            side: BorderSide(
                              color: selected
                                  ? const Color(0xFFF97316)
                                  : Colors.white24,
                            ),
                          ),
                          onPressed: p.settled
                              ? null
                              : () {
                                  setState(() {
                                    if (p.pick == null) {
                                      if (cash < 1000) {
                                        _showSnack(
                                          t(
                                            'تحتاج 1,000 💵 للتوقع',
                                            'Need 1,000 💵 to predict',
                                          ),
                                          color: Colors.redAccent,
                                        );
                                        return;
                                      }
                                      cash -= 1000;
                                    }
                                    p.pick = opt;
                                  });
                                },
                          child: Text(
                            opt,
                            style: TextStyle(
                              color: selected ? Colors.white : Colors.white70,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          );
        }),
        const SizedBox(height: 12),
        Text(
          t('🏆 جدول ترتيب الدوري', '🏆 League Standings'),
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFF141923),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            children: List.generate(leagueTable.length, (i) {
              final c = leagueTable[i];
              return ListTile(
                dense: true,
                leading: CircleAvatar(
                  radius: 13,
                  backgroundColor: c.isUser
                      ? const Color(0xFFF97316)
                      : Colors.white12,
                  child: Text(
                    '${i + 1}',
                    style: const TextStyle(fontSize: 11, color: Colors.white),
                  ),
                ),
                title: Text(
                  isAr ? c.nameAr : c.nameEn,
                  style: TextStyle(
                    fontWeight: c.isUser ? FontWeight.bold : FontWeight.normal,
                    fontSize: 13,
                  ),
                ),
                trailing: Text(
                  '${c.pts} ${t('نقطة', 'PTS')}',
                  style: const TextStyle(
                    color: Color(0xFF22C55E),
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              );
            }),
          ),
        ),
      ],
    );
  }

  Widget _buildTeamScreen() {
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: squad.length,
      itemBuilder: (_, i) {
        final pl = squad[i];
        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: const Color(0xFF141923),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white10),
          ),
          child: Row(
            children: [
              Text('${pl.flag} ', style: const TextStyle(fontSize: 18)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isAr ? pl.nameAr : pl.nameEn,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    Text(
                      '⚽ ${pl.goals}  •  ⚡ ${formatNum(pl.influence)}  •  LVL ${pl.level}',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF22C55E),
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  minimumSize: Size.zero,
                ),
                onPressed: () {
                  if (cash >= 500) {
                    setState(() {
                      cash -= 500;
                      pl.level++;
                      pl.influence += 450;
                      totalInfluence += 450;
                    });
                  } else {
                    _showSnack(
                      t('تحتاج 500 💵 للتطوير', 'Need 500 💵 to upgrade'),
                      color: Colors.redAccent,
                    );
                  }
                },
                child: const Text(
                  '+500 💵',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAccountScreen() {
    final trophies = [
      t('كأس الدوري الممتاز', 'Premier League Cup'),
      t('كأس السوبر', 'Super Cup'),
      t('دوري الأبطال', 'Champions Cup'),
      t('كأس النخبة', 'Elite Trophy'),
      t('درع التحدي', 'Challenge Shield'),
      t('كأس القارات', 'Continental Cup'),
    ];

    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF141923),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              Text(selectedCountry.flag, style: const TextStyle(fontSize: 36)),
              const SizedBox(width: 14),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    playerName,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '$clubName  •  LVL $level',
                    style: const TextStyle(
                      color: Color(0xFFF97316),
                      fontSize: 13,
                    ),
                  ),
                  Text(
                    '${t('إجمالي التأثير:', 'Total Influence:')} ${formatNum(totalInfluence)}',
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Text(
          t('📊 آخر 5 مواسم', '📊 Last 5 Seasons'),
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFF141923),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: ['S1: #3', 'S2: #2', 'S3: #1 🏆', 'S4: #2', 'S5: #1 🏆']
                .map(
                  (s) => Text(
                    s,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFF59E0B),
                    ),
                  ),
                )
                .toList(),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          t('🏆 خزانة البطولات', '🏆 Trophy Cabinet'),
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: trophies.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            childAspectRatio: 1.1,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
          ),
          itemBuilder: (_, i) => Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFF141923),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Color(0xFFF59E0B).withValues(alpha: 0.4),
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.emoji_events,
                  color: Color(0xFFF59E0B),
                  size: 28,
                ),
                const SizedBox(height: 4),
                Text(
                  trophies[i],
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 10),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
