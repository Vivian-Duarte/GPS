import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:google_fonts/google_fonts.dart';

const _green = Color(0xFF153F35);
const _greenDark = Color(0xFF0D2C25);
const _lime = Color(0xFFD8F04A);
const _cream = Color(0xFFF4F0E6);
const _ink = Color(0xFF17211D);
const _muted = Color(0xFF69736E);
const _heroAsset = 'assets/quadra_tenis.png';

void main() {
  runApp(const TennisApp());
}

class TennisApp extends StatelessWidget {
  const TennisApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Placeholder — Quadras de tênis',
      locale: const Locale('pt', 'BR'),
      supportedLocales: const [
        Locale('pt', 'BR'),
        Locale('en'),
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: _cream,
        colorScheme: ColorScheme.fromSeed(seedColor: _green),
        textTheme: GoogleFonts.dmSansTextTheme().apply(
          bodyColor: _ink,
          displayColor: _ink,
        ),
      ),
      home: const TennisLandingPage(),
    );
  }
}

class Court {
  const Court(this.name, this.type, this.price, this.slots, this.alignment);

  final String name;
  final String type;
  final int price;
  final List<String> slots;
  final Alignment alignment;
}

const _courts = [
  Court(
    'Quadra Central',
    'Saibro',
    120,
    ['08:00', '09:30', '17:00', '18:30'],
    Alignment.center,
  ),
  Court(
    'Quadra Jardim',
    'Saibro',
    95,
    ['07:00', '10:00', '16:00', '19:00'],
    Alignment(0.28, 0),
  ),
  Court(
    'Quadra Coberta',
    'Piso rápido',
    140,
    ['08:30', '11:00', '14:30', '20:00'],
    Alignment(0.56, 0),
  ),
];

class TennisLandingPage extends StatefulWidget {
  const TennisLandingPage({super.key});

  @override
  State<TennisLandingPage> createState() => _TennisLandingPageState();
}

class _TennisLandingPageState extends State<TennisLandingPage> {
  final _scrollController = ScrollController();
  final _courtsKey = GlobalKey();
  final _stepsKey = GlobalKey();
  final _clubKey = GlobalKey();

  int _selectedCourt = 0;
  String _selectedTime = '17:00';
  DateTime _date = DateTime(2026, 4, 18);
  bool _booked = false;

  bool get _isDesktop => MediaQuery.sizeOf(context).width > 980;
  bool get _isMobile => MediaQuery.sizeOf(context).width <= 680;

  Future<void> _scrollTo(GlobalKey key) async {
    final target = key.currentContext;
    if (target == null) return;
    await Scrollable.ensureVisible(
      target,
      duration: const Duration(milliseconds: 650),
      curve: Curves.easeInOutCubic,
    );
  }

  Future<void> _chooseDate() async {
    final result = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2025),
      lastDate: DateTime(2030),
      locale: const Locale('pt', 'BR'),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(
            primary: _green,
            onPrimary: Colors.white,
            surface: _cream,
            onSurface: _ink,
          ),
        ),
        child: child!,
      ),
    );
    if (result != null) setState(() => _date = result);
  }

  void _openLogin() {
    showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Fechar',
      barrierColor: Colors.transparent,
      transitionDuration: const Duration(milliseconds: 250),
      pageBuilder: (context, animation, secondaryAnimation) {
        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
          child: ColoredBox(
            color: const Color(0xAD05120E),
            child: SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: LoginModal(onClose: () => Navigator.pop(context)),
                ),
              ),
            ),
          ),
        );
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOut,
        );
        return FadeTransition(
          opacity: curved,
          child: ScaleTransition(
            scale: Tween(begin: .98, end: 1.0).animate(curved),
            child: SlideTransition(
              position: Tween(
                begin: const Offset(0, .025),
                end: Offset.zero,
              ).animate(curved),
              child: child,
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SelectionArea(
        child: SingleChildScrollView(
          controller: _scrollController,
          child: Column(
            children: [
              _HeroSection(
                mobile: _isMobile,
                desktop: _isDesktop,
                date: _date,
                onDate: _chooseDate,
                onLogin: _openLogin,
                onCourts: () => _scrollTo(_courtsKey),
                onSteps: () => _scrollTo(_stepsKey),
                onClub: () => _scrollTo(_clubKey),
              ),
              Container(
                key: _courtsKey,
                child: _CourtsSection(
                  mobile: _isMobile,
                  desktop: _isDesktop,
                  selectedCourt: _selectedCourt,
                  selectedTime: _selectedTime,
                  booked: _booked,
                  onCourt: (index) {
                    setState(() {
                      _selectedCourt = index;
                      _selectedTime = _courts[index].slots.first;
                      _booked = false;
                    });
                  },
                  onTime: (time) {
                    setState(() {
                      _selectedTime = time;
                      _booked = false;
                    });
                  },
                  onBook: () => setState(() => _booked = true),
                ),
              ),
              Container(
                key: _stepsKey,
                child: _StepsSection(mobile: _isMobile),
              ),
              Container(
                key: _clubKey,
                child: _Footer(mobile: _isMobile, onLogin: _openLogin),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroSection extends StatelessWidget {
  const _HeroSection({
    required this.mobile,
    required this.desktop,
    required this.date,
    required this.onDate,
    required this.onLogin,
    required this.onCourts,
    required this.onSteps,
    required this.onClub,
  });

  final bool mobile;
  final bool desktop;
  final DateTime date;
  final VoidCallback onDate;
  final VoidCallback onLogin;
  final VoidCallback onCourts;
  final VoidCallback onSteps;
  final VoidCallback onClub;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final imageHeight = mobile ? 760.0 : 780.0;
    final cardHeight = mobile ? 332.0 : (desktop ? 112.0 : 190.0);
    final sectionHeight = imageHeight + cardHeight / 2;
    final horizontal = mobile ? 20.0 : width * .06;

    return SizedBox(
      height: sectionHeight,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            bottom: cardHeight / 2,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(_heroAsset, fit: BoxFit.cover),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [
                        const Color(0xD1071812),
                        const Color(0x85081A14),
                        const Color(0x1706120E),
                      ],
                      stops: const [0, .46, .78],
                    ),
                  ),
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [
                        const Color(0x7304140F),
                        Colors.transparent,
                      ],
                      stops: const [0, .48],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: _Header(
              mobile: mobile,
              desktop: desktop,
              onLogin: onLogin,
              onCourts: onCourts,
              onSteps: onSteps,
              onClub: onClub,
            ),
          ),
          Positioned(
            top: mobile ? 176 : 190,
            left: horizontal,
            right: horizontal,
            child: _HeroCopy(mobile: mobile, onCourts: onCourts),
          ),
          Positioned(
            left: horizontal,
            right: horizontal,
            bottom: 0,
            child: _AvailabilityCard(
              mobile: mobile,
              desktop: desktop,
              date: date,
              onDate: onDate,
              onSearch: onCourts,
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.mobile,
    required this.desktop,
    required this.onLogin,
    required this.onCourts,
    required this.onSteps,
    required this.onClub,
  });

  final bool mobile;
  final bool desktop;
  final VoidCallback onLogin;
  final VoidCallback onCourts;
  final VoidCallback onSteps;
  final VoidCallback onClub;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: mobile ? 76 : 92,
      padding: EdgeInsets.symmetric(
          horizontal: mobile ? 20 : MediaQuery.sizeOf(context).width * .06),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0x33FFFFFF))),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const _Brand(color: Colors.white),
          if (desktop)
            Row(
              children: [
                _NavLink('Quadras', onCourts),
                const SizedBox(width: 36),
                _NavLink('Como funciona', onSteps),
                const SizedBox(width: 36),
                _NavLink('O clube', onClub),
              ],
            ),
          OutlinedButton.icon(
            onPressed: onLogin,
            icon: const Icon(Icons.person_outline, size: 17),
            label: mobile
                ? const SizedBox.shrink()
                : const Text('Área do proprietário'),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white,
              backgroundColor: const Color(0x0FFFFFFF),
              side: const BorderSide(color: Color(0x6BFFFFFF)),
              minimumSize: mobile ? const Size(42, 42) : null,
              padding: mobile
                  ? EdgeInsets.zero
                  : const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
              shape: const StadiumBorder(),
              textStyle: GoogleFonts.dmSans(fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}

class _NavLink extends StatelessWidget {
  const _NavLink(this.label, this.onTap);
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(
        foregroundColor: const Color(0xD1FFFFFF),
        padding: EdgeInsets.zero,
        textStyle: GoogleFonts.dmSans(fontSize: 14),
      ),
      child: Text(label),
    );
  }
}

class _HeroCopy extends StatelessWidget {
  const _HeroCopy({required this.mobile, required this.onCourts});
  final bool mobile;
  final VoidCallback onCourts;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final titleSize = mobile ? 57.0 : (width * .067).clamp(58.0, 100.0);
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 790),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _Eyebrow('Seu próximo jogo começa aqui'),
          Text.rich(
            TextSpan(
              children: [
                const TextSpan(text: 'O lugar certo\npara a sua '),
                TextSpan(
                  text: 'melhor partida.',
                  style: GoogleFonts.instrumentSerif(
                    color: _lime,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
            style: GoogleFonts.instrumentSerif(
              color: Colors.white,
              fontSize: titleSize,
              height: .91,
              letterSpacing: mobile ? -2 : -3.2,
            ),
          ),
          const SizedBox(height: 28),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Text(
              'Quadras excepcionais, horários flexíveis e uma reserva tão simples quanto um bom saque.',
              style: GoogleFonts.dmSans(
                color: const Color(0xC2FFFFFF),
                fontSize: mobile ? 14 : 17,
                height: 1.6,
              ),
            ),
          ),
          const SizedBox(height: 28),
          _LimeButton(
            label: 'Encontrar uma quadra',
            onPressed: onCourts,
            rounded: true,
          ),
        ],
      ),
    );
  }
}

class _AvailabilityCard extends StatelessWidget {
  const _AvailabilityCard({
    required this.mobile,
    required this.desktop,
    required this.date,
    required this.onDate,
    required this.onSearch,
  });

  final bool mobile;
  final bool desktop;
  final DateTime date;
  final VoidCallback onDate;
  final VoidCallback onSearch;

  String get formattedDate =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final fields = [
      const _SearchField(
        icon: Icons.location_on_outlined,
        label: 'Local',
        value: 'São Paulo, SP',
      ),
      _SearchField(
        icon: Icons.calendar_today_outlined,
        label: 'Data',
        value: formattedDate,
        onTap: onDate,
      ),
      const _SearchField(
        icon: Icons.schedule_outlined,
        label: 'Período',
        value: 'Todos os horários',
      ),
    ];

    return Container(
      padding: const EdgeInsets.all(14),
      color: Colors.white,
      constraints: BoxConstraints(minHeight: desktop ? 112 : 0),
      child: mobile
          ? Column(
              children: [
                ...fields,
                SizedBox(
                  width: double.infinity,
                  height: 60,
                  child: _LimeButton(
                    label: 'Ver disponibilidade',
                    onPressed: onSearch,
                  ),
                ),
              ],
            )
          : desktop
              ? IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(flex: 12, child: fields[0]),
                    Expanded(flex: 11, child: fields[1]),
                    Expanded(flex: 12, child: fields[2]),
                    const SizedBox(width: 8,),
                    SizedBox(
                      width: 224,
                      child: _LimeButton(
                        label: 'Ver disponibilidade',
                        onPressed: onSearch,
                      ),
                    ),
                  ],
                )
              )
              : Column(
                  children: [
                    Row(children: [
                      Expanded(child: fields[0]),
                      Expanded(child: fields[1])
                    ]),
                    Row(
                      children: [
                        Expanded(child: fields[2]),
                        SizedBox(
                          width: MediaQuery.sizeOf(context).width * .42,
                          height: 76,
                          child: _LimeButton(
                            label: 'Ver disponibilidade',
                            onPressed: onSearch,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({
    required this.icon,
    required this.label,
    required this.value,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 68),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        decoration: const BoxDecoration(
          border: Border(
            right: BorderSide(color: Color(0xFFE8EBE8)),
            bottom: BorderSide(color: Color(0xFFE8EBE8)),
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: const Color(0xFF628071), size: 21),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label.toUpperCase(),
                    style: GoogleFonts.dmSans(
                      color: const Color(0xFF85908B),
                      fontSize: 10,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    value,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.dmSans(
                      color: _ink,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CourtsSection extends StatelessWidget {
  const _CourtsSection({
    required this.mobile,
    required this.desktop,
    required this.selectedCourt,
    required this.selectedTime,
    required this.booked,
    required this.onCourt,
    required this.onTime,
    required this.onBook,
  });

  final bool mobile;
  final bool desktop;
  final int selectedCourt;
  final String selectedTime;
  final bool booked;
  final ValueChanged<int> onCourt;
  final ValueChanged<String> onTime;
  final VoidCallback onBook;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final side = mobile ? 20.0 : width * .06;
    final visibleCourts =
        !desktop && !mobile ? _courts.take(2).toList() : _courts;

    return Container(
      constraints: const BoxConstraints(maxWidth: 1500),
      padding:
          EdgeInsets.fromLTRB(side, mobile ? 94 : 94, side, mobile ? 75 : 110),
      child: Column(
        children: [
          _SectionHeading(mobile: mobile),
          const SizedBox(height: 44),
          if (mobile)
            Column(
              children: [
                for (var i = 0; i < visibleCourts.length; i++) ...[
                  _CourtCard(
                    court: visibleCourts[i],
                    selected: selectedCourt == i,
                    onTap: () => onCourt(i),
                  ),
                  if (i != visibleCourts.length - 1) const SizedBox(height: 18),
                ],
              ],
            )
          else
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = 0; i < visibleCourts.length; i++) ...[
                  Expanded(
                    child: _CourtCard(
                      court: visibleCourts[i],
                      selected: selectedCourt == i,
                      onTap: () => onCourt(i),
                    ),
                  ),
                  if (i != visibleCourts.length - 1) const SizedBox(width: 18),
                ],
              ],
            ),
          const SizedBox(height: 40),
          _BookingPanel(
            mobile: mobile,
            desktop: desktop,
            court: _courts[selectedCourt],
            selectedTime: selectedTime,
            booked: booked,
            onTime: onTime,
            onBook: onBook,
          ),
        ],
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.mobile});
  final bool mobile;

  @override
  Widget build(BuildContext context) {
    final title = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _Eyebrow('Escolha seu espaço', dark: true),
        Text(
          'Quadras disponíveis',
          style: _serif(
            fontSize: mobile
                ? 47
                : (MediaQuery.sizeOf(context).width * .05).clamp(44, 70),
            height: 1,
            letterSpacing: -2,
          ),
        ),
      ],
    );
    final copy = ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Text(
        'Ambientes cuidados nos mínimos detalhes para você se preocupar apenas com o próximo ponto.',
        style: GoogleFonts.dmSans(color: _muted, fontSize: 14, height: 1.65),
      ),
    );
    if (mobile) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [title, const SizedBox(height: 18), copy],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [Expanded(child: title), copy],
    );
  }
}

class _CourtCard extends StatefulWidget {
  const _CourtCard({
    required this.court,
    required this.selected,
    required this.onTap,
  });

  final Court court;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_CourtCard> createState() => _CourtCardState();
}

class _CourtCardState extends State<_CourtCard> {
  bool hovered = false;

  @override
  Widget build(BuildContext context) {
    final active = hovered || widget.selected;
    return MouseRegion(
      onEnter: (_) => setState(() => hovered = true),
      onExit: (_) => setState(() => hovered = false),
      cursor: SystemMouseCursors.click,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        transform: Matrix4.translationValues(0, active ? -6 : 0, 0),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(
            color: active ? const Color(0xFF9BAC7F) : Colors.transparent,
          ),
          boxShadow: active
              ? const [
                  BoxShadow(
                    color: Color(0x1A122B22),
                    blurRadius: 40,
                    offset: Offset(0, 18),
                  ),
                ]
              : null,
        ),
        padding: const EdgeInsets.all(10),
        child: InkWell(
          onTap: widget.onTap,
          child: Column(
            children: [
              SizedBox(
                height: MediaQuery.sizeOf(context).width <= 680 ? 225 : 260,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    AnimatedScale(
                      scale: hovered ? 1.04 : 1,
                      duration: const Duration(milliseconds: 500),
                      child: Image.asset(
                        _heroAsset,
                        fit: BoxFit.cover,
                        alignment: widget.court.alignment,
                      ),
                    ),
                    Positioned(
                      top: 14,
                      left: 14,
                      child: Container(
                        color: const Color(0xEBFFFFFF),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 11, vertical: 7),
                        child: Text(
                          widget.court.type.toUpperCase(),
                          style: GoogleFonts.dmSans(
                              fontSize: 10, letterSpacing: 1),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 22, 10, 18),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(widget.court.name, style: _serif(fontSize: 25)),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(
                                Icons.location_on_outlined,
                                size: 15,
                                color: _muted,
                              ),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  'Clube Placeholder · São Paulo',
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.dmSans(
                                    color: _muted,
                                    fontSize: 11,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'a partir de',
                          style: GoogleFonts.dmSans(
                            color: const Color(0xFF87908B),
                            fontSize: 9,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: 'R\$ ${widget.court.price}',
                                style: GoogleFonts.dmSans(
                                  color: _green,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              TextSpan(
                                text: ' / hora',
                                style: GoogleFonts.dmSans(
                                  color: _muted,
                                  fontSize: 10,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                decoration: const BoxDecoration(
                  border: Border(top: BorderSide(color: Color(0xFFEDF0EC))),
                ),
                padding: const EdgeInsets.fromLTRB(10, 15, 10, 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Ver horários',
                      style: GoogleFonts.dmSans(
                        color: _green,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Icon(Icons.arrow_forward, size: 17, color: _green),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BookingPanel extends StatelessWidget {
  const _BookingPanel({
    required this.mobile,
    required this.desktop,
    required this.court,
    required this.selectedTime,
    required this.booked,
    required this.onTime,
    required this.onBook,
  });

  final bool mobile;
  final bool desktop;
  final Court court;
  final String selectedTime;
  final bool booked;
  final ValueChanged<String> onTime;
  final VoidCallback onBook;

  @override
  Widget build(BuildContext context) {
    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const _Eyebrow('Reserve em poucos passos', dark: false),
        Text(court.name, style: _serif(color: Colors.white, fontSize: 30)),
        const SizedBox(height: 8),
        Row(
          children: [
            const Icon(Icons.calendar_today_outlined,
                size: 17, color: Color(0x9EFFFFFF)),
            const SizedBox(width: 8),
            Text(
              '18 de abril, sábado · 1 hora',
              style: GoogleFonts.dmSans(
                  color: const Color(0x9EFFFFFF), fontSize: 12),
            ),
          ],
        ),
      ],
    );

    final times = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'Escolha um horário',
          style:
              GoogleFonts.dmSans(color: const Color(0xA6FFFFFF), fontSize: 11),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            for (var i = 0; i < court.slots.length; i++) ...[
              Expanded(
                child: _TimeButton(
                  time: court.slots[i],
                  selected: selectedTime == court.slots[i],
                  onTap: () => onTime(court.slots[i]),
                ),
              ),
              if (i != court.slots.length - 1) const SizedBox(width: 8),
            ],
          ],
        ),
      ],
    );

    final total = Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'TOTAL',
              style: GoogleFonts.dmSans(
                color: const Color(0x8CFFFFFF),
                fontSize: 10,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              'R\$ ${court.price}',
              style: GoogleFonts.dmSans(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(width: 20),
        Expanded(
          child: SizedBox(
            height: 48,
            child: _LimeButton(
              label: booked ? 'Horário selecionado' : 'Continuar reserva',
              leading: booked ? Icons.check : null,
              onPressed: onBook,
            ),
          ),
        ),
      ],
    );

    return Container(
      width: double.infinity,
      color: _green,
      padding: EdgeInsets.symmetric(
        horizontal: mobile ? 22 : 36,
        vertical: mobile ? 28 : 32,
      ),
      child: mobile
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                details,
                const SizedBox(height: 28),
                times,
                const SizedBox(height: 28),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Align(alignment: Alignment.centerLeft, child: total),
                  ],
                ),
              ],
            )
          : desktop
              ? Row(
                  children: [
                    Expanded(flex: 11, child: details),
                    const SizedBox(width: 40),
                    Expanded(flex: 15, child: times),
                    const SizedBox(width: 40),
                    Expanded(flex: 10, child: total),
                  ],
                )
              : Column(
                  children: [
                    Row(
                      children: [
                        Expanded(child: details),
                        const SizedBox(width: 40),
                        Expanded(flex: 2, child: times),
                      ],
                    ),
                    const SizedBox(height: 28),
                    Align(
                        alignment: Alignment.centerRight,
                        child: SizedBox(width: 340, child: total)),
                  ],
                ),
    );
  }
}

class _TimeButton extends StatelessWidget {
  const _TimeButton({
    required this.time,
    required this.selected,
    required this.onTap,
  });
  final String time;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        foregroundColor: selected ? _greenDark : Colors.white,
        backgroundColor: selected ? _lime : Colors.transparent,
        side: BorderSide(color: selected ? _lime : const Color(0x4DFFFFFF)),
        padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 11),
        shape: const RoundedRectangleBorder(),
        textStyle: GoogleFonts.dmSans(
          fontSize: 13,
          fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
        ),
      ),
      child: Text(time),
    );
  }
}

class _StepsSection extends StatelessWidget {
  const _StepsSection({required this.mobile});
  final bool mobile;

  @override
  Widget build(BuildContext context) {
    final side = mobile ? 20.0 : MediaQuery.sizeOf(context).width * .06;
    final intro = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _Eyebrow('Sem complicação', dark: true),
        Text(
          'Da vontade de jogar\nà quadra em minutos.',
          style: _serif(
            fontSize: mobile
                ? 47
                : (MediaQuery.sizeOf(context).width * .05).clamp(44, 70),
            height: 1,
            letterSpacing: -2,
          ),
        ),
      ],
    );
    const stepData = [
      (
        '01',
        'Escolha a quadra',
        'Compare opções, pisos e horários disponíveis.'
      ),
      (
        '02',
        'Defina seu horário',
        'Selecione o melhor momento para a sua partida.'
      ),
      (
        '03',
        'Confirme a reserva',
        'Preencha seus dados e pronto. Sem precisar criar conta.'
      ),
    ];
    final steps = mobile
        ? Column(
            children: [
              for (var i = 0; i < stepData.length; i++) ...[
                _Step(data: stepData[i], compact: true),
                if (i != stepData.length - 1) const SizedBox(height: 30),
              ],
            ],
          )
        : Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < stepData.length; i++) ...[
                Expanded(child: _Step(data: stepData[i], compact: false)),
                if (i != stepData.length - 1) const SizedBox(width: 30),
              ],
            ],
          );

    return Container(
      color: const Color(0xFFE8E2D5),
      padding:
          EdgeInsets.symmetric(horizontal: side, vertical: mobile ? 75 : 110),
      child: mobile
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [intro, const SizedBox(height: 60), steps],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 9, child: intro),
                SizedBox(width: MediaQuery.sizeOf(context).width * .08),
                Expanded(flex: 15, child: steps),
              ],
            ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.data, required this.compact});
  final (String, String, String) data;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Color(0xFFBDC1B5))),
      ),
      padding: const EdgeInsets.only(top: 25),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(data.$1,
              style: _serif(color: const Color(0xFF628071), fontSize: 19)),
          SizedBox(height: compact ? 20 : 45),
          Text(data.$2, style: _serif(fontSize: 24)),
          const SizedBox(height: 12),
          Text(
            data.$3,
            style: GoogleFonts.dmSans(color: _muted, fontSize: 13, height: 1.6),
          ),
        ],
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer({required this.mobile, required this.onLogin});
  final bool mobile;
  final VoidCallback onLogin;

  @override
  Widget build(BuildContext context) {
    final children = [
      const _Brand(color: Colors.white),
      Text(
        'Mais quadra. Mais jogo. Mais você.',
        style: GoogleFonts.dmSans(color: const Color(0x80FFFFFF), fontSize: 12),
      ),
      TextButton(
        onPressed: onLogin,
        style: TextButton.styleFrom(
          foregroundColor: Colors.white,
          padding: EdgeInsets.zero,
          textStyle: GoogleFonts.dmSans(
            fontSize: 12,
            decoration: TextDecoration.underline,
            decorationColor: Colors.white,
          ),
        ),
        child: const Text('Acesso do proprietário'),
      ),
    ];
    return Container(
      width: double.infinity,
      color: _greenDark,
      padding: EdgeInsets.symmetric(
        horizontal: mobile ? 20 : MediaQuery.sizeOf(context).width * .06,
        vertical: mobile ? 45 : 40,
      ),
      child: mobile
          ? Column(children: [
              children[0],
              const SizedBox(height: 20),
              children[1],
              const SizedBox(height: 20),
              children[2]
            ])
          : Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: children,
            ),
    );
  }
}

class LoginModal extends StatefulWidget {
  const LoginModal({required this.onClose, super.key});
  final VoidCallback onClose;

  @override
  State<LoginModal> createState() => _LoginModalState();
}

class _LoginModalState extends State<LoginModal> {
  bool remember = false;

  @override
  Widget build(BuildContext context) {
    final mobile = MediaQuery.sizeOf(context).width <= 680;
    return Material(
      color: const Color(0xFFF8F5ED),
      elevation: 24,
      child: Container(
        width: 470,
        padding: EdgeInsets.fromLTRB(
          mobile ? 25 : 50,
          mobile ? 42 : 50,
          mobile ? 25 : 50,
          mobile ? 30 : 50,
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const BallLogo(color: _green, size: 30),
                const SizedBox(height: 35),
                const _Eyebrow('Área exclusiva', dark: true),
                Text(
                  'Bem-vindo de volta.',
                  style: _serif(
                    fontSize: mobile ? 40 : 47,
                    letterSpacing: -1.5,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Acesse para gerenciar quadras, horários e reservas.',
                  style: GoogleFonts.dmSans(color: _muted, fontSize: 13),
                ),
                const SizedBox(height: 30),
                const _LoginField(
                  label: 'E-mail',
                  hint: 'proprietario@clube.com',
                  type: TextInputType.emailAddress,
                ),
                const SizedBox(height: 16),
                const _LoginField(
                  label: 'Senha',
                  hint: 'Sua senha',
                  obscure: true,
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    InkWell(
                      onTap: () => setState(() => remember = !remember),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 20,
                            height: 20,
                            child: Checkbox(
                              value: remember,
                              activeColor: _green,
                              onChanged: (value) =>
                                  setState(() => remember = value ?? false),
                            ),
                          ),
                          const SizedBox(width: 7),
                          Text(
                            'Lembrar de mim',
                            style:
                                GoogleFonts.dmSans(color: _muted, fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: () {},
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        foregroundColor: _green,
                        textStyle: GoogleFonts.dmSans(
                          fontSize: 11,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                      child: const Text('Esqueci minha senha'),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: FilledButton(
                    onPressed: () {},
                    style: FilledButton.styleFrom(
                      backgroundColor: _green,
                      foregroundColor: Colors.white,
                      shape: const RoundedRectangleBorder(),
                      textStyle: GoogleFonts.dmSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('Entrar na plataforma'),
                        SizedBox(width: 12),
                        Icon(Icons.arrow_forward, size: 18),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Center(
                  child: Text(
                    'Esta é uma demonstração visual. O acesso ainda não está conectado.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.dmSans(
                      color: const Color(0xFF8C938E),
                      fontSize: 9,
                    ),
                  ),
                ),
              ],
            ),
            Positioned(
              top: 8,
              right: 8,
              child: IconButton(
                onPressed: widget.onClose,
                color: const Color(0xFF6F7772),
                icon: const Icon(Icons.close),
                tooltip: 'Fechar',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LoginField extends StatelessWidget {
  const _LoginField({
    required this.label,
    required this.hint,
    this.type,
    this.obscure = false,
  });

  final String label;
  final String hint;
  final TextInputType? type;
  final bool obscure;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.dmSans(fontSize: 11, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 50,
          child: TextField(
            keyboardType: type,
            obscureText: obscure,
            style: GoogleFonts.dmSans(fontSize: 13),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: GoogleFonts.dmSans(
                  color: const Color(0xFF8C938E), fontSize: 13),
              contentPadding: const EdgeInsets.symmetric(horizontal: 14),
              filled: true,
              fillColor: Colors.white,
              enabledBorder: const OutlineInputBorder(
                borderSide: BorderSide(color: Color(0xFFD3D5CC)),
                borderRadius: BorderRadius.zero,
              ),
              focusedBorder: const OutlineInputBorder(
                borderSide: BorderSide(color: _green),
                borderRadius: BorderRadius.zero,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Eyebrow extends StatelessWidget {
  const _Eyebrow(this.text, {this.dark = false});
  final String text;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Text(
        text.toUpperCase(),
        style: GoogleFonts.dmSans(
          color: dark ? const Color(0xFF497463) : _lime,
          fontSize: 11,
          fontWeight: FontWeight.w600,
          letterSpacing: 2.4,
        ),
      ),
    );
  }
}

class _LimeButton extends StatelessWidget {
  const _LimeButton({
    required this.label,
    required this.onPressed,
    this.rounded = false,
    this.leading,
  });

  final String label;
  final VoidCallback onPressed;
  final bool rounded;
  final IconData? leading;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: _lime,
        foregroundColor: _greenDark,
        padding: const EdgeInsets.symmetric(horizontal: 23, vertical: 16),
        shape: rounded ? const StadiumBorder() : const RoundedRectangleBorder(),
        textStyle:
            GoogleFonts.dmSans(fontSize: 13, fontWeight: FontWeight.w600),
      ),
      child: Row(
        mainAxisSize: rounded ? MainAxisSize.min : MainAxisSize.max,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (leading != null) ...[
            Icon(leading, size: 18),
            const SizedBox(width: 10),
          ],
          Flexible(
              child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis)),
          if (leading == null) ...[
            const SizedBox(width: 16),
            const Icon(Icons.arrow_forward, size: 18),
          ],
        ],
      ),
    );
  }
}

class _Brand extends StatelessWidget {
  const _Brand({required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        BallLogo(color: color, size: 30),
        const SizedBox(width: 11),
        Text(
          'placeholder',
          style: GoogleFonts.dmSans(
            color: color,
            fontSize: 20,
            fontWeight: FontWeight.w600,
            letterSpacing: -.4,
          ),
        ),
      ],
    );
  }
}

class BallLogo extends StatelessWidget {
  const BallLogo({required this.color, required this.size, super.key});
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: -.31,
      child: CustomPaint(
        size: Size.square(size),
        painter: _BallPainter(color),
      ),
    );
  }
}

class _BallPainter extends CustomPainter {
  const _BallPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawCircle(size.center(Offset.zero), size.width / 2 - .75, paint);
    final path = Path()
      ..moveTo(size.width * .53, -2)
      ..cubicTo(
        size.width * .88,
        size.height * .25,
        size.width * .88,
        size.height * .75,
        size.width * .53,
        size.height + 2,
      );
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _BallPainter oldDelegate) =>
      oldDelegate.color != color;
}

TextStyle _serif({
  Color color = _ink,
  required double fontSize,
  double? height,
  double? letterSpacing,
}) {
  return GoogleFonts.instrumentSerif(
    color: color,
    fontSize: fontSize,
    height: height,
    letterSpacing: letterSpacing,
    fontWeight: FontWeight.w400,
  );
}
