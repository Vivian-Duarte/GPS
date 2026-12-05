import 'dart:ui';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;

import 'widgets/booking_form_dialog.dart';

import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';

import 'models/quadra.dart';
import 'screens/owner_dashboard.dart';
import 'services/agendamento_service.dart';
import 'services/api_exception.dart';
import 'services/auth_service.dart';
import 'services/quadra_service.dart';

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

class TennisApp extends StatefulWidget {
  const TennisApp({super.key, this.httpClient});

  final http.Client? httpClient;

  @override
  State<TennisApp> createState() => _TennisAppState();
}

class _TennisAppState extends State<TennisApp> {
  late final http.Client _httpClient;
  late final bool _ownsHttpClient;

  late final QuadraService _quadraService;
  late final AgendamentoService _agendamentoService;
  late final AuthService _authService;

  String? _ownerToken;

  @override
  void initState() {
    super.initState();

    _ownsHttpClient = widget.httpClient == null;

    _httpClient = widget.httpClient ?? http.Client();

    _quadraService = QuadraService(client: _httpClient);

    _agendamentoService = AgendamentoService(client: _httpClient);

    _authService = AuthService(_httpClient);
  }

  @override
  void dispose() {
    if (_ownsHttpClient) {
      _httpClient.close();
    }

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Placeholder — Quadras de tênis',
      locale: const Locale('pt', 'BR'),
      supportedLocales: const [Locale('pt', 'BR'), Locale('en')],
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
      home: _ownerToken == null
          ? TennisLandingPage(
              quadraService: _quadraService,
              agendamentoService: _agendamentoService,
              authService: _authService,
              onAuthenticated: (token) {
                setState(() {
                  _ownerToken = token;
                });
              },
            )
          : OwnerDashboard(
              token: _ownerToken!,
              quadraService: _quadraService,
              onLogout: () {
                setState(() {
                  _ownerToken = null;
                });
              },
            ),
    );
  }
}

String _formatPrice(double value) {
  final formatted = value.toStringAsFixed(2).replaceAll('.', ',');

  return formatted.endsWith(',00')
      ? formatted.substring(0, formatted.length - 3)
      : formatted;
}

String _formatBookingDate(DateTime date) {
  const weekdays = [
    'segunda-feira',
    'terça-feira',
    'quarta-feira',
    'quinta-feira',
    'sexta-feira',
    'sábado',
    'domingo',
  ];

  const months = [
    'janeiro',
    'fevereiro',
    'março',
    'abril',
    'maio',
    'junho',
    'julho',
    'agosto',
    'setembro',
    'outubro',
    'novembro',
    'dezembro',
  ];

  final weekday = weekdays[date.weekday - 1];
  final month = months[date.month - 1];

  return '${date.day} de $month, $weekday · 1 hora';
}

String _formatBookingEndTime(String time) {
  final hour = int.parse(time.substring(0, 2));
  final endHour = ((hour + 1) % 24).toString().padLeft(2, '0');

  return '$endHour:${time.substring(3, 5)}';
}

String _formatBookingInterval(String time) {
  return '${time.substring(0, 5)} - ${_formatBookingEndTime(time)}';
}

const _temporarySlots = <String>['08:00', '09:30', '15:00', '17:00', '18:30'];

class Court {
  const Court({
    required this.id,
    required this.name,
    required this.type,
    required this.price,
    required this.slots,
    required this.alignment,
  });

  final int id;
  final String name;
  final String type;
  final double price;
  final List<String> slots;
  final Alignment alignment;

  factory Court.fromQuadra(Quadra quadra, int index) {
    return Court(
      id: quadra.id,
      name: quadra.nome,
      type: quadra.tipoPiso,
      price: quadra.valorHora,
      slots: _temporarySlots,
      alignment: index == 0 ? Alignment.center : const Alignment(0.28, 0),
    );
  }
}

class TennisLandingPage extends StatefulWidget {
  const TennisLandingPage({
    super.key,
    required this.quadraService,
    required this.agendamentoService,
    required this.authService,
    required this.onAuthenticated,
  });

  final QuadraService quadraService;
  final AgendamentoService agendamentoService;
  final AuthService authService;
  final ValueChanged<String> onAuthenticated;

  @override
  State<TennisLandingPage> createState() => _TennisLandingPageState();
}

class _TennisLandingPageState extends State<TennisLandingPage> {
  final _scrollController = ScrollController();
  final _courtsKey = GlobalKey();
  final _stepsKey = GlobalKey();
  final _clubKey = GlobalKey();
  late final QuadraService _quadraService;
  late final AgendamentoService _agendamentoService;

  List<Court> _courts = [];

  bool _isLoadingCourts = true;

  String? _courtsError;

  int _selectedCourt = 0;
  String _selectedTime = '17:00';
  DateTime _date = DateUtils.dateOnly(DateTime.now());

  bool _booked = false;

  Set<String> _occupiedTimes = {};

  bool _isLoadingAvailability = false;

  String? _availabilityError;

  int _availabilityRequestId = 0;
  bool _isSubmittingBooking = false;
  @override
  void initState() {
    super.initState();

    _quadraService = widget.quadraService;
    _agendamentoService = widget.agendamentoService;

    _loadCourts();
  }

  Future<void> _loadCourts() async {
    try {
      final quadras = await _quadraService.listarQuadras();

      if (!mounted) return;

      final loadedCourts = [
        for (var i = 0; i < quadras.length; i++)
          Court.fromQuadra(quadras[i], i),
      ];

      setState(() {
        _courts = loadedCourts;
        _selectedCourt = 0;
        _selectedTime = '17:00';
        _occupiedTimes = {};
        _availabilityError = null;
        _isLoadingAvailability = false;
        _booked = false;
        _isLoadingCourts = false;
        _courtsError = null;
      });

      if (loadedCourts.isNotEmpty) {
        await _loadOccupiedTimes();
      }
    } catch (error) {
      debugPrint('Erro ao carregar quadras: $error');

      if (!mounted) return;

      setState(() {
        _isLoadingCourts = false;
        _courtsError =
            'Não foi possível carregar as quadras. '
            'Verifique se o servidor Django está em execução.';
      });
    }
  }

  Future<void> _loadOccupiedTimes() async {
    if (_courts.isEmpty ||
        _selectedCourt < 0 ||
        _selectedCourt >= _courts.length) {
      return;
    }

    final requestId = ++_availabilityRequestId;
    final court = _courts[_selectedCourt];
    final selectedDate = _date;
    final preferredTime = _selectedTime;

    setState(() {
      _isLoadingAvailability = true;
      _availabilityError = null;
      _occupiedTimes = {};
      _selectedTime = '';
      _booked = false;
    });

    try {
      final occupied = await _agendamentoService.listarHorariosOcupados(
        quadraId: court.id,
        data: selectedDate,
      );

      if (!mounted || requestId != _availabilityRequestId) return;

      final nextSelectedTime =
          court.slots.contains(preferredTime) &&
              !occupied.contains(preferredTime)
          ? preferredTime
          : court.slots.firstWhere(
              (time) => !occupied.contains(time),
              orElse: () => '',
            );

      setState(() {
        _occupiedTimes = occupied;
        _selectedTime = nextSelectedTime;
        _isLoadingAvailability = false;
        _availabilityError = null;
      });
    } catch (error) {
      debugPrint('Erro ao consultar horários: $error');

      if (!mounted || requestId != _availabilityRequestId) return;

      setState(() {
        _occupiedTimes = {};
        _selectedTime = '';
        _isLoadingAvailability = false;
        _availabilityError =
            'Não foi possível consultar os horários. '
            'Verifique se o Django está em execução e tente novamente.';
      });
    }
  }

  Future<void> _bookSelectedSlot() async {
    if (_isSubmittingBooking ||
        _isLoadingAvailability ||
        _availabilityError != null ||
        _selectedTime.isEmpty ||
        _occupiedTimes.contains(_selectedTime) ||
        _courts.isEmpty ||
        _selectedCourt < 0 ||
        _selectedCourt >= _courts.length) {
      return;
    }

    final court = _courts[_selectedCourt];
    final selectedDate = _date;
    final selectedTime = _selectedTime;

    final dados = await showDialog<Map<String, String>>(
      context: context,
      builder: (_) {
        return BookingFormDialog(
          courtName: court.name,
          dateLabel: _formatBookingDate(selectedDate),
          selectedTime: _formatBookingInterval(selectedTime),
        );
      },
    );

    if (dados == null || !mounted) return;

    setState(() {
      _isSubmittingBooking = true;
    });

    try {
      final agendamento = await _agendamentoService.criarAgendamento(
        quadraId: court.id,
        nomeCliente: dados['nome']!,
        telefoneCliente: dados['telefone']!,
        data: selectedDate,
        horarioInicio: selectedTime,
      );

      if (!mounted) return;

      setState(() {
        _occupiedTimes = {..._occupiedTimes, selectedTime};
        _booked = true;
      });

      await showDialog<void>(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            icon: const Icon(
              Icons.check_circle_outline,
              color: _green,
              size: 48,
            ),
            title: Text(
              agendamento.status == 'CONFIRMADO'
                  ? 'Reserva confirmada!'
                  : 'Solicitação registrada!',
            ),
            content: Text(
              'Sua solicitação foi registrada com sucesso.\n\n'
              'Código: ${agendamento.id}\n'
              'Cliente: ${agendamento.nomeCliente}\n'
              'Telefone: ${agendamento.telefoneCliente}\n'
              'Quadra: ${agendamento.quadraNome}\n'
              'Data: ${_formatBookingDate(agendamento.data)}\n'
              'Horário: ${_formatBookingInterval(agendamento.horarioInicio)}\n'
              'Duração: 60 minutos\n'
              'Status: ${agendamento.status}',
            ),
            actions: [
              FilledButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Entendi'),
              ),
            ],
          );
        },
      );
    } catch (error) {
      if (!mounted) return;

      final mensagem = error is ApiException
          ? error.message
          : 'Não foi possível conectar ao servidor. '
                'Verifique se o Django está em execução.';

      await showDialog<void>(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            icon: const Icon(Icons.error_outline, color: Colors.red, size: 42),
            title: const Text('Não foi possível realizar a reserva'),
            content: Text(mensagem),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Fechar'),
              ),
            ],
          );
        },
      );
    } finally {
      if (mounted) {
        await _loadOccupiedTimes();
      }

      if (mounted) {
        setState(() {
          _isSubmittingBooking = false;
        });
      }
    }
  }

  void _retryLoadCourts() {
    setState(() {
      _isLoadingCourts = true;
      _courtsError = null;
    });

    _loadCourts();
  }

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
    if (_isSubmittingBooking) return;

    final today = DateUtils.dateOnly(DateTime.now());

    final result = await showDatePicker(
      context: context,
      initialDate: _date.isBefore(today) ? today : _date,
      firstDate: today,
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

    if (result != null) {
      setState(() {
        _date = DateUtils.dateOnly(result);
        _booked = false;
      });

      await _loadOccupiedTimes();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _openLogin() async {
    final token = await showGeneralDialog<String>(
      context: context,
      barrierDismissible: false,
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
                  child: LoginModal(
                    authService: widget.authService,
                    onClose: () => Navigator.pop(context),
                  ),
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

    if (!mounted || token == null) return;

    widget.onAuthenticated(token);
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
                  date: _date,
                  occupiedTimes: _occupiedTimes,
                  isLoadingAvailability: _isLoadingAvailability,
                  availabilityError: _availabilityError,
                  courts: _courts,
                  isLoading: _isLoadingCourts,
                  error: _courtsError,
                  onRetry: _retryLoadCourts,
                  selectedCourt: _selectedCourt,
                  selectedTime: _selectedTime,
                  booked: _booked,
                  onCourt: (index) {
                    if (_isSubmittingBooking ||
                        index < 0 ||
                        index >= _courts.length) {
                      return;
                    }

                    setState(() {
                      _selectedCourt = index;
                      _booked = false;
                    });

                    _loadOccupiedTimes();
                  },
                  onTime: (time) {
                    if (_isSubmittingBooking ||
                        _isLoadingAvailability ||
                        _availabilityError != null ||
                        _occupiedTimes.contains(time)) {
                      return;
                    }

                    setState(() {
                      _selectedTime = time;
                      _booked = false;
                    });
                  },
                  onBook: _bookSelectedSlot,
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
                      colors: [const Color(0x7304140F), Colors.transparent],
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
        horizontal: mobile ? 20 : MediaQuery.sizeOf(context).width * .06,
      ),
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
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 224,
                    child: _LimeButton(
                      label: 'Ver disponibilidade',
                      onPressed: onSearch,
                    ),
                  ),
                ],
              ),
            )
          : Column(
              children: [
                Row(
                  children: [
                    Expanded(child: fields[0]),
                    Expanded(child: fields[1]),
                  ],
                ),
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
    required this.date,
    required this.occupiedTimes,
    required this.isLoadingAvailability,
    required this.availabilityError,
    required this.selectedCourt,
    required this.selectedTime,
    required this.booked,
    required this.onCourt,
    required this.onTime,
    required this.onBook,
    required this.courts,
    required this.isLoading,
    required this.error,
    required this.onRetry,
  });

  final bool mobile;
  final bool desktop;

  final DateTime date;
  final Set<String> occupiedTimes;
  final bool isLoadingAvailability;
  final String? availabilityError;

  final int selectedCourt;
  final String selectedTime;
  final bool booked;
  final ValueChanged<int> onCourt;
  final ValueChanged<String> onTime;
  final VoidCallback onBook;
  final List<Court> courts;
  final bool isLoading;
  final String? error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final side = mobile ? 20.0 : width * .06;
    final visibleCourts = !desktop && !mobile
        ? courts.take(2).toList()
        : courts;

    return Container(
      constraints: const BoxConstraints(maxWidth: 1500),
      padding: EdgeInsets.fromLTRB(
        side,
        mobile ? 94 : 94,
        side,
        mobile ? 75 : 110,
      ),
      child: Column(
        children: [
          _SectionHeading(mobile: mobile),

          const SizedBox(height: 44),

          if (isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 48),
              child: Center(child: CircularProgressIndicator(color: _green)),
            )
          else if (error != null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 32),
              child: Column(
                children: [
                  Text(
                    error!,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.dmSans(color: _muted),
                  ),
                  const SizedBox(height: 12),
                  TextButton.icon(
                    onPressed: onRetry,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Tentar novamente'),
                  ),
                ],
              ),
            )
          else if (courts.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 32),
              child: Text('Nenhuma quadra ativa foi encontrada.'),
            )
          else if (mobile)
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

          if (!isLoading && error == null && courts.isNotEmpty) ...[
            const SizedBox(height: 40),

            _BookingPanel(
              mobile: mobile,
              desktop: desktop,
              court: courts[selectedCourt],
              date: date,
              occupiedTimes: occupiedTimes,
              isLoadingAvailability: isLoadingAvailability,
              availabilityError: availabilityError,
              selectedTime: selectedTime,
              booked: booked,
              onTime: onTime,
              onBook: onBook,
            ),
          ],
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
      children: [
        Expanded(child: title),
        copy,
      ],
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
                          horizontal: 11,
                          vertical: 7,
                        ),
                        child: Text(
                          widget.court.type.toUpperCase(),
                          style: GoogleFonts.dmSans(
                            fontSize: 10,
                            letterSpacing: 1,
                          ),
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
                                text: 'R\$ ${_formatPrice(widget.court.price)}',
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
    required this.date,
    required this.occupiedTimes,
    required this.isLoadingAvailability,
    required this.availabilityError,
    required this.selectedTime,
    required this.booked,
    required this.onTime,
    required this.onBook,
  });

  final bool mobile;
  final bool desktop;
  final Court court;

  final DateTime date;
  final Set<String> occupiedTimes;
  final bool isLoadingAvailability;
  final String? availabilityError;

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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(
              Icons.calendar_today_outlined,
              size: 17,
              color: Color(0x9EFFFFFF),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                _formatBookingDate(date),
                softWrap: true,
                style: GoogleFonts.dmSans(
                  color: const Color(0x9EFFFFFF),
                  fontSize: 12,
                ),
              ),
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
          style: GoogleFonts.dmSans(
            color: const Color(0xA6FFFFFF),
            fontSize: 11,
          ),
        ),
        const SizedBox(height: 12),

        if (isLoadingAvailability)
          const SizedBox(
            height: 42,
            child: Center(
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2, color: _lime),
              ),
            ),
          )
        else if (availabilityError != null)
          Text(
            availabilityError!,
            style: GoogleFonts.dmSans(
              color: const Color(0xFFFFD6D6),
              fontSize: 11,
            ),
          )
        else if (court.slots.every((time) => occupiedTimes.contains(time)))
          Text(
            'Todos os horários estão ocupados nesta data.',
            style: GoogleFonts.dmSans(
              color: const Color(0xA6FFFFFF),
              fontSize: 11,
            ),
          )
        else
          Row(
            children: [
              for (var i = 0; i < court.slots.length; i++) ...[
                Expanded(
                  child: _TimeButton(
                    time: court.slots[i],
                    selected: selectedTime == court.slots[i],
                    occupied: occupiedTimes.contains(court.slots[i]),
                    onTap: () => onTime(court.slots[i]),
                  ),
                ),
                if (i != court.slots.length - 1) const SizedBox(width: 8),
              ],
            ],
          ),
      ],
    );

    final canContinue =
        selectedTime.isNotEmpty &&
        !isLoadingAvailability &&
        availabilityError == null &&
        !occupiedTimes.contains(selectedTime) &&
        !booked;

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
              'R\$ ${_formatPrice(court.price)}',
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
              onPressed: canContinue ? onBook : null,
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
                  child: SizedBox(width: 340, child: total),
                ),
              ],
            ),
    );
  }
}

class _TimeButton extends StatelessWidget {
  const _TimeButton({
    required this.time,
    required this.selected,
    required this.occupied,
    required this.onTap,
  });

  final String time;
  final bool selected;
  final bool occupied;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: occupied ? 'Horário já reservado' : 'Selecionar horário',
      child: OutlinedButton(
        onPressed: occupied ? null : onTap,
        style: OutlinedButton.styleFrom(
          foregroundColor: selected ? _greenDark : Colors.white,
          disabledForegroundColor: const Color(0x66FFFFFF),
          backgroundColor: selected
              ? _lime
              : occupied
              ? const Color(0x1AFFFFFF)
              : Colors.transparent,
          disabledBackgroundColor: const Color(0x1AFFFFFF),
          side: BorderSide(
            color: selected
                ? _lime
                : occupied
                ? const Color(0x33FFFFFF)
                : const Color(0x4DFFFFFF),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 11),
          shape: const RoundedRectangleBorder(),
          textStyle: GoogleFonts.dmSans(
            fontSize: 13,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(time),
            const SizedBox(height: 3),
            Text(
              'até ${_formatBookingEndTime(time)}',
              style: const TextStyle(fontSize: 10),
            ),
          ],
        ),
      ),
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
        'Compare opções, pisos e horários disponíveis.',
      ),
      (
        '02',
        'Defina seu horário',
        'Selecione o melhor momento para a sua partida.',
      ),
      (
        '03',
        'Confirme a reserva',
        'Preencha seus dados e pronto. Sem precisar criar conta.',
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
      padding: EdgeInsets.symmetric(
        horizontal: side,
        vertical: mobile ? 75 : 110,
      ),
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
          Text(
            data.$1,
            style: _serif(color: const Color(0xFF628071), fontSize: 19),
          ),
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
    final screenWidth = MediaQuery.sizeOf(context).width;

    // Utiliza layout vertical em telas menores que 1120 pixels.
    final compact = mobile || screenWidth <= 1120;

    final children = <Widget>[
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
        horizontal: mobile ? 20 : screenWidth * .06,
        vertical: mobile ? 45 : 40,
      ),
      child: compact
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                children[0],
                const SizedBox(height: 20),
                children[1],
                const SizedBox(height: 20),
                children[2],
              ],
            )
          : Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: children,
            ),
    );
  }
}

class LoginModal extends StatefulWidget {
  const LoginModal({
    required this.authService,
    required this.onClose,
    super.key,
  });

  final AuthService authService;
  final VoidCallback onClose;

  @override
  State<LoginModal> createState() => _LoginModalState();
}

class _LoginModalState extends State<LoginModal> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isSubmitting = false;
  bool _obscurePassword = true;
  String? _error;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSubmitting) return;

    final username = _usernameController.text.trim();
    final password = _passwordController.text;

    if (username.isEmpty || password.isEmpty) {
      setState(() {
        _error = 'Preencha o usuário e a senha.';
      });
      return;
    }

    setState(() {
      _isSubmitting = true;
      _error = null;
    });

    try {
      final token = await widget.authService.login(
        username: username,
        password: password,
      );

      if (!mounted || ModalRoute.of(context)?.isCurrent != true) {
        return;
      }

      Navigator.of(context).pop(token);
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _error = error is ApiException
            ? error.message
            : 'Não foi possível conectar ao servidor. '
                  'Tente novamente.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  Widget _buildField({
    required String label,
    required String hint,
    required TextEditingController controller,
    bool password = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.dmSans(fontSize: 11, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          enabled: !_isSubmitting,
          obscureText: password && _obscurePassword,
          textInputAction: password
              ? TextInputAction.done
              : TextInputAction.next,
          onSubmitted: password ? (_) => _submit() : null,
          style: GoogleFonts.dmSans(fontSize: 13),
          decoration: InputDecoration(
            hintText: hint,
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 16,
            ),
            enabledBorder: const OutlineInputBorder(
              borderSide: BorderSide(color: Color(0xFFD3D5CC)),
              borderRadius: BorderRadius.zero,
            ),
            focusedBorder: const OutlineInputBorder(
              borderSide: BorderSide(color: _green),
              borderRadius: BorderRadius.zero,
            ),
            suffixIcon: password
                ? IconButton(
                    tooltip: _obscurePassword
                        ? 'Mostrar senha'
                        : 'Ocultar senha',
                    onPressed: () {
                      setState(() {
                        _obscurePassword = !_obscurePassword;
                      });
                    },
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                  )
                : null,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final mobile = MediaQuery.sizeOf(context).width <= 680;

    return Material(
      color: const Color(0xFFF8F5ED),
      elevation: 24,
      child: Container(
        width: MediaQuery.sizeOf(context).width < 510
            ? MediaQuery.sizeOf(context).width - 40
            : 470,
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
                _buildField(
                  label: 'Nome de usuário',
                  hint: 'proprietario',
                  controller: _usernameController,
                ),
                const SizedBox(height: 16),
                _buildField(
                  label: 'Senha',
                  hint: 'Sua senha',
                  controller: _passwordController,
                  password: true,
                ),
                const SizedBox(height: 8),
                const Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: null,
                    child: Text('Esqueci minha senha'),
                  ),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    color: const Color(0xFFFCE8E6),
                    child: Text(
                      _error!,
                      style: const TextStyle(
                        color: Color(0xFFB3261E),
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: FilledButton(
                    onPressed: _isSubmitting ? null : _submit,
                    style: FilledButton.styleFrom(
                      backgroundColor: _green,
                      foregroundColor: Colors.white,
                      shape: const RoundedRectangleBorder(),
                    ),
                    child: _isSubmitting
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Row(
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
                    'Acesso exclusivo do proprietário.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.dmSans(
                      color: const Color(0xFF8C938E),
                      fontSize: 10,
                    ),
                  ),
                ),
              ],
            ),
            Positioned(
              top: 8,
              right: 8,
              child: IconButton(
                onPressed: _isSubmitting ? null : widget.onClose,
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
  final VoidCallback? onPressed;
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
        textStyle: GoogleFonts.dmSans(
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
      child: Row(
        mainAxisSize: rounded ? MainAxisSize.min : MainAxisSize.max,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (leading != null) ...[
            Icon(leading, size: 18),
            const SizedBox(width: 10),
          ],
          if (rounded)
            Text(
              label,
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.ellipsis,
            )
          else
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
              ),
            ),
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
      child: CustomPaint(size: Size.square(size), painter: _BallPainter(color)),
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
