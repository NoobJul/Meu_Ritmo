import 'package:flutter/material.dart';

import 'models/app_models.dart';
import 'repositories/local_repository.dart';
import 'services/notification_service.dart';
import 'services/speech_service.dart';
import 'settings/app_settings.dart';

Future<void> main() async {
  // Plugins precisam do binding antes de acessar armazenamento/notificações.
  WidgetsFlutterBinding.ensureInitialized();
  final settings = AppSettings();
  await settings.load();
  await NotificationService.instance.initialize();
  runApp(MeuRitmoApp(settings: settings));
}

class MeuRitmoApp extends StatelessWidget {
  const MeuRitmoApp({required this.settings, super.key});

  final AppSettings settings;

  @override
  Widget build(BuildContext context) {
    // AnimatedBuilder evita adicionar um pacote de estado neste protótipo.
    // MELHORIA FUTURA: usar Provider/Riverpod quando houver mais controladores.
    return AnimatedBuilder(
      animation: settings,
      builder: (context, _) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Meu Ritmo',
        theme: _buildTheme(Brightness.light),
        darkTheme: _buildTheme(Brightness.dark),
        themeMode: settings.darkMode ? ThemeMode.dark : ThemeMode.light,
        builder: (context, child) {
          final media = MediaQuery.of(context);
          return MediaQuery(
            data: media.copyWith(
              textScaler: TextScaler.linear(settings.textScale),
              disableAnimations: settings.reduceMotion,
            ),
            child: child!,
          );
        },
        home: HomePage(settings: settings),
      ),
    );
  }

  /// Gera os temas claro e escuro a partir da mesma identidade visual.
  ThemeData _buildTheme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final scheme = settings.highContrast
        ? (isDark
            ? const ColorScheme.highContrastDark()
            : const ColorScheme.highContrastLight())
        : ColorScheme.fromSeed(
            seedColor: const Color(0xFF386A62),
            brightness: brightness,
          );
    return ThemeData(
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      useMaterial3: true,
      pageTransitionsTheme: settings.reduceMotion
          ? const PageTransitionsTheme(builders: {
              TargetPlatform.android: _NoTransitionBuilder(),
              TargetPlatform.iOS: _NoTransitionBuilder(),
              TargetPlatform.windows: _NoTransitionBuilder(),
            })
          : const PageTransitionsTheme(),
      textTheme: const TextTheme(
        headlineSmall: TextStyle(fontWeight: FontWeight.w700),
        titleMedium: TextStyle(fontWeight: FontWeight.w700),
        bodyLarge: TextStyle(fontSize: 17, height: 1.4),
      ),
    );
  }
}

class _NoTransitionBuilder extends PageTransitionsBuilder {
  const _NoTransitionBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) =>
      child;
}

class HomePage extends StatefulWidget {
  const HomePage({required this.settings, super.key});

  final AppSettings settings;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // O índice zero é o novo menu inicial. Os atalhos mudam este mesmo índice.
  int _index = 0;

  static const _titles = [
    'Meu Ritmo',
    'Minha rotina',
    'Minhas tarefas',
    'Quero comunicar',
    'Meu plano de pausa',
  ];

  @override
  Widget build(BuildContext context) {
    final pages = [
      InitialMenuPage(onSelect: (index) => setState(() => _index = index)),
      const RoutinePage(),
      const TasksPage(),
      CommunicationPage(settings: widget.settings),
      const CalmPlanPage(),
    ];
    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_index]),
        actions: [
          IconButton(
            tooltip: 'Configurações',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => SettingsPage(settings: widget.settings),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(child: pages[_index]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
        onDestinationSelected: (value) => setState(() => _index = value),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.home_outlined), label: 'Início'),
          NavigationDestination(
              icon: Icon(Icons.calendar_today_outlined), label: 'Rotina'),
          NavigationDestination(
              icon: Icon(Icons.checklist_outlined), label: 'Tarefas'),
          NavigationDestination(
              icon: Icon(Icons.chat_bubble_outline), label: 'Comunicar'),
          NavigationDestination(
              icon: Icon(Icons.self_improvement_outlined), label: 'Pausa'),
        ],
      ),
    );
  }
}

/// Menu inicial com atalhos grandes e uma descrição simples de cada área.
/// MELHORIA FUTURA: mostrar aqui a próxima atividade carregada do repositório.
class InitialMenuPage extends StatelessWidget {
  const InitialMenuPage({required this.onSelect, super.key});

  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Olá! O que você precisa agora?',
            style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 8),
        Text(
          'Escolha uma área. Você poderá voltar ao início pelo menu inferior.',
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        const SizedBox(height: 24),
        _MenuShortcut(
          icon: Icons.calendar_today_outlined,
          title: 'Ver minha rotina',
          subtitle: 'Organizar atividades e lembretes',
          onTap: () => onSelect(1),
        ),
        _MenuShortcut(
          icon: Icons.checklist_outlined,
          title: 'Acompanhar tarefas',
          subtitle: 'Concluir uma atividade em pequenas etapas',
          onTap: () => onSelect(2),
        ),
        _MenuShortcut(
          icon: Icons.chat_bubble_outline,
          title: 'Comunicar algo',
          subtitle: 'Usar cartões com texto e voz',
          onTap: () => onSelect(3),
        ),
        _MenuShortcut(
          icon: Icons.self_improvement_outlined,
          title: 'Preciso de uma pausa',
          subtitle: 'Abrir meu plano de regulação',
          onTap: () => onSelect(4),
        ),
      ],
    );
  }
}

class _MenuShortcut extends StatelessWidget {
  const _MenuShortcut({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        minTileHeight: 88,
        leading: CircleAvatar(radius: 26, child: Icon(icon, size: 28)),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}

class RoutinePage extends StatefulWidget {
  const RoutinePage({super.key});

  @override
  State<RoutinePage> createState() => _RoutinePageState();
}

class _RoutinePageState extends State<RoutinePage> {
  final _repository = LocalRepository();
  List<RoutineItem> _items = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final items = await _repository.loadRoutine();
    if (!mounted) return;
    setState(() {
      _items = items;
      _loading = false;
    });
  }

  Future<void> _openForm([RoutineItem? current]) async {
    final result = await Navigator.push<RoutineItem>(
      context,
      MaterialPageRoute(builder: (_) => RoutineFormPage(item: current)),
    );
    if (result == null) return;
    setState(() {
      final index = _items.indexWhere((item) => item.id == result.id);
      if (index == -1) {
        _items.add(result);
      } else {
        _items[index] = result;
      }
      _items.sort((a, b) => a.time.compareTo(b.time));
    });
    await _repository.saveRoutine(_items);
  }

  Future<void> _delete(RoutineItem item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir atividade?'),
        content: Text('“${item.title}” será removida da rotina.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar')),
          FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Excluir')),
        ],
      ),
    );
    if (confirmed != true) return;
    setState(() => _items.removeWhere((current) => current.id == item.id));
    await _repository.saveRoutine(_items);
  }

  Future<void> _toggle(RoutineItem item, bool value) async {
    final index = _items.indexWhere((current) => current.id == item.id);
    setState(() => _items[index] = item.copyWith(completed: value));
    await _repository.saveRoutine(_items);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openForm,
        icon: const Icon(Icons.add),
        label: const Text('Nova atividade'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        children: [
          _InfoBanner(
            icon: Icons.wb_sunny_outlined,
            text: _items.isEmpty
                ? 'Sua rotina está vazia. Adicione uma atividade.'
                : 'Hoje há ${_items.length} atividades. Toque em uma para editar.',
          ),
          const SizedBox(height: 16),
          ..._items.map((item) => Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  minTileHeight: 76,
                  leading: Checkbox(
                    value: item.completed,
                    onChanged: (value) => _toggle(item, value ?? false),
                  ),
                  title: Text(
                    item.title,
                    style: item.completed
                        ? const TextStyle(
                            decoration: TextDecoration.lineThrough)
                        : null,
                  ),
                  subtitle: Text(item.time),
                  onTap: () => _openForm(item),
                  trailing: IconButton(
                    tooltip: 'Excluir ${item.title}',
                    onPressed: () => _delete(item),
                    icon: const Icon(Icons.delete_outline),
                  ),
                ),
              )),
        ],
      ),
    );
  }
}

class RoutineFormPage extends StatefulWidget {
  const RoutineFormPage({this.item, super.key});

  final RoutineItem? item;

  @override
  State<RoutineFormPage> createState() => _RoutineFormPageState();
}

class _RoutineFormPageState extends State<RoutineFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late TimeOfDay _time;

  @override
  void initState() {
    super.initState();
    _title = TextEditingController(text: widget.item?.title ?? '');
    final parts = (widget.item?.time ?? '08:00').split(':');
    _time = TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
  }

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  String get _formattedTime =>
      '${_time.hour.toString().padLeft(2, '0')}:${_time.minute.toString().padLeft(2, '0')}';

  Future<void> _chooseTime() async {
    final value = await showTimePicker(context: context, initialTime: _time);
    if (value != null) setState(() => _time = value);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final result = RoutineItem(
      id: widget.item?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      title: _title.text.trim(),
      time: _formattedTime,
      completed: widget.item?.completed ?? false,
    );
    if (mounted) Navigator.pop(context, result);
  }

  Future<void> _scheduleReminder() async {
    if (!_formKey.currentState!.validate()) return;
    final allowed = await NotificationService.instance.requestPermission();
    if (!allowed || !mounted) return;
    await NotificationService.instance.scheduleDaily(
      id: widget.item?.id.hashCode ?? _title.text.hashCode,
      title: _title.text.trim(),
      hour: _time.hour,
      minute: _time.minute,
    );
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lembrete diário ativado.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: Text(
              widget.item == null ? 'Nova atividade' : 'Editar atividade')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _title,
              decoration: const InputDecoration(
                  labelText: 'Nome da atividade', border: OutlineInputBorder()),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Informe o nome'
                  : null,
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: _chooseTime,
              icon: const Icon(Icons.schedule),
              label: Text('Horário: $_formattedTime'),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: _scheduleReminder,
              icon: const Icon(Icons.notifications_active_outlined),
              label: const Text('Ativar lembrete diário'),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.save_outlined),
                label: const Text('Salvar')),
          ],
        ),
      ),
    );
  }
}

class TasksPage extends StatefulWidget {
  const TasksPage({super.key});

  @override
  State<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends State<TasksPage> {
  final _repository = LocalRepository();
  List<TaskStep> _steps = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadSteps();
  }

  /// Recupera as marcações salvas. Antes, elas eram perdidas ao trocar a tela.
  Future<void> _loadSteps() async {
    final steps = await _repository.loadTaskSteps();
    if (!mounted) return;
    setState(() {
      _steps = steps;
      _loading = false;
    });
  }

  Future<void> _toggleStep(TaskStep step, bool completed) async {
    final wasComplete = _allComplete;
    final index = _steps.indexWhere((item) => item.id == step.id);
    if (index == -1) return;

    setState(() {
      _steps[index] = step.copyWith(completed: completed);
    });
    await _repository.saveTaskSteps(_steps);

    // O aviso aparece apenas na transição para 100%, não a cada reconstrução.
    if (!wasComplete && _allComplete && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Todas as etapas foram concluídas!')),
      );
    }
  }

  bool get _allComplete =>
      _steps.isNotEmpty && _steps.every((step) => step.completed);

  Future<void> _resetSteps() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reiniciar esta tarefa?'),
        content: const Text('Todas as etapas voltarão para não concluídas.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar')),
          FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Reiniciar')),
        ],
      ),
    );
    if (confirmed != true) return;
    setState(() {
      _steps = _steps.map((step) => step.copyWith(completed: false)).toList();
    });
    await _repository.saveTaskSteps(_steps);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    final completed = _steps.where((step) => step.completed).length;
    final progress = _steps.isEmpty ? 0.0 : completed / _steps.length;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Expanded(
              child: Text('Preparar para a consulta',
                  style: Theme.of(context).textTheme.headlineSmall),
            ),
            IconButton(
              tooltip: 'Reiniciar etapas',
              onPressed: _steps.isEmpty ? null : _resetSteps,
              icon: const Icon(Icons.restart_alt),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Semantics(
          label: '$completed de ${_steps.length} etapas concluídas',
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 12,
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          _allComplete
              ? 'Tarefa concluída. Você pode reiniciar quando precisar.'
              : '$completed de ${_steps.length} etapas concluídas',
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 20),
        ..._steps.map((step) => Card(
              child: CheckboxListTile(
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                value: step.completed,
                title: Text(
                  step.title,
                  style: step.completed
                      ? const TextStyle(decoration: TextDecoration.lineThrough)
                      : null,
                ),
                controlAffinity: ListTileControlAffinity.leading,
                onChanged: (value) => _toggleStep(step, value ?? false),
              ),
            )),
      ],
    );
  }
}

class CommunicationPage extends StatefulWidget {
  const CommunicationPage({required this.settings, super.key});

  final AppSettings settings;

  @override
  State<CommunicationPage> createState() => _CommunicationPageState();
}

class _CommunicationPageState extends State<CommunicationPage> {
  final _repository = LocalRepository();
  final _speech = SpeechService();
  List<CommunicationCardData> _cards = [];
  bool _loading = true;

  static const _icons = [
    Icons.pause_circle_outline,
    Icons.help_outline,
    Icons.volume_off_outlined,
    Icons.healing_outlined,
    Icons.thumb_up_outlined,
    Icons.thumb_down_outlined,
  ];

  static const _colors = [
    Color(0xFFDCEDE8),
    Color(0xFFFFE7B8),
    Color(0xFFE3E3F5),
    Color(0xFFFFDAD6),
    Color(0xFFD8EAD2),
    Color(0xFFF2DEDE),
  ];

  // Paleta equivalente, com luminosidade reduzida para o tema escuro.
  static const _darkColors = [
    Color(0xFF244C45),
    Color(0xFF5C481E),
    Color(0xFF363654),
    Color(0xFF623A36),
    Color(0xFF34512F),
    Color(0xFF593838),
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final cards = await _repository.loadCards();
    if (!mounted) return;
    setState(() {
      _cards = cards;
      _loading = false;
    });
  }

  Future<void> _edit([CommunicationCardData? current]) async {
    final controller = TextEditingController(text: current?.text ?? '');
    var iconIndex = current?.iconIndex ?? 0;
    final result = await showDialog<CommunicationCardData>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(current == null ? 'Novo cartão' : 'Editar cartão'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: controller,
                autofocus: true,
                decoration: const InputDecoration(
                    labelText: 'Mensagem', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<int>(
                initialValue: iconIndex,
                decoration: const InputDecoration(
                    labelText: 'Ícone', border: OutlineInputBorder()),
                items: List.generate(
                  _icons.length,
                  (index) => DropdownMenuItem(
                      value: index, child: Icon(_icons[index])),
                ),
                onChanged: (value) =>
                    setDialogState(() => iconIndex = value ?? 0),
              ),
            ],
          ),
          actions: [
            if (current != null)
              TextButton(
                onPressed: () => Navigator.pop(
                  context,
                  CommunicationCardData(
                      id: current.id, text: '', iconIndex: -1),
                ),
                child: const Text('Excluir'),
              ),
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancelar')),
            FilledButton(
              onPressed: () {
                final text = controller.text.trim();
                if (text.isEmpty) return;
                Navigator.pop(
                  context,
                  CommunicationCardData(
                    id: current?.id ??
                        DateTime.now().microsecondsSinceEpoch.toString(),
                    text: text,
                    iconIndex: iconIndex,
                  ),
                );
              },
              child: const Text('Salvar'),
            ),
          ],
        ),
      ),
    );
    controller.dispose();
    if (result == null) return;
    setState(() {
      if (result.iconIndex == -1) {
        _cards.removeWhere((card) => card.id == result.id);
      } else {
        final index = _cards.indexWhere((card) => card.id == result.id);
        if (index == -1) {
          _cards.add(result);
        } else {
          _cards[index] = result;
        }
      }
    });
    await _repository.saveCards(_cards);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton(
        tooltip: 'Novo cartão',
        onPressed: _edit,
        child: const Icon(Icons.add),
      ),
      body: GridView.builder(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.05,
        ),
        itemCount: _cards.length,
        itemBuilder: (context, index) {
          final card = _cards[index];
          final visualIndex = card.iconIndex.clamp(0, _icons.length - 1);
          final isDark = Theme.of(context).brightness == Brightness.dark;
          return Semantics(
            button: true,
            label: 'Comunicar: ${card.text}',
            child: Card(
              color: (isDark ? _darkColors : _colors)[visualIndex],
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () async {
                  if (widget.settings.speechEnabled) {
                    await _speech.speak(card.text);
                  }
                  if (context.mounted) {
                    ScaffoldMessenger.of(context)
                        .showSnackBar(SnackBar(content: Text(card.text)));
                  }
                },
                onLongPress: () => _edit(card),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(_icons[visualIndex], size: 46),
                      const SizedBox(height: 10),
                      Text(card.text,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 4),
                      const Text('Segure para editar',
                          style: TextStyle(fontSize: 11)),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class CalmPlanPage extends StatefulWidget {
  const CalmPlanPage({super.key});

  @override
  State<CalmPlanPage> createState() => _CalmPlanPageState();
}

class _CalmPlanPageState extends State<CalmPlanPage> {
  double _level = 2;

  @override
  Widget build(BuildContext context) {
    final urgent = _level >= 4;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Como você está agora?',
            style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 8),
        Text('Nível ${_level.round()} de 5'),
        Slider(
          value: _level,
          min: 1,
          max: 5,
          divisions: 4,
          label: _level.round().toString(),
          onChanged: (value) => setState(() => _level = value),
        ),
        _InfoBanner(
          icon: urgent ? Icons.warning_amber : Icons.favorite_outline,
          urgent: urgent,
          text: urgent
              ? 'Vá para um lugar tranquilo e avise alguém de confiança.'
              : 'Escolha uma ação para se sentir mais confortável.',
        ),
        const SizedBox(height: 20),
        const _PlanAction(
            icon: Icons.headphones,
            title: 'Colocar os fones',
            subtitle: 'Reduzir o barulho ao redor'),
        const _PlanAction(
            icon: Icons.meeting_room_outlined,
            title: 'Ir para um lugar tranquilo',
            subtitle: 'Diminuir luz, movimento e pessoas'),
        const _PlanAction(
            icon: Icons.message_outlined,
            title: 'Avisar meu contato',
            subtitle: 'Enviar uma mensagem pedindo ajuda'),
      ],
    );
  }
}

class SettingsPage extends StatelessWidget {
  const SettingsPage({required this.settings, super.key});

  final AppSettings settings;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Configurações')),
      body: AnimatedBuilder(
        animation: settings,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Tema e acessibilidade são opções independentes: uma pessoa pode
            // preferir tema escuro sem necessariamente querer alto contraste.
            SwitchListTile(
              secondary: const Icon(Icons.dark_mode_outlined),
              title: const Text('Tela escura'),
              subtitle: const Text('Usar cores escuras em todo o aplicativo'),
              value: settings.darkMode,
              onChanged: settings.setDarkMode,
            ),
            SwitchListTile(
              title: const Text('Ler cartões em voz alta'),
              subtitle: const Text('Usa a voz disponível no aparelho'),
              value: settings.speechEnabled,
              onChanged: settings.setSpeechEnabled,
            ),
            SwitchListTile(
              title: const Text('Contraste elevado'),
              value: settings.highContrast,
              onChanged: settings.setHighContrast,
            ),
            SwitchListTile(
              title: const Text('Reduzir animações'),
              value: settings.reduceMotion,
              onChanged: settings.setReduceMotion,
            ),
            const SizedBox(height: 16),
            Text('Tamanho do texto: ${(settings.textScale * 100).round()}%'),
            Slider(
              value: settings.textScale,
              min: 0.9,
              max: 1.5,
              divisions: 6,
              label: '${(settings.textScale * 100).round()}%',
              onChanged: settings.setTextScale,
            ),
            const SizedBox(height: 24),
            OutlinedButton.icon(
              onPressed: () async {
                final allowed =
                    await NotificationService.instance.requestPermission();
                if (allowed) await NotificationService.instance.showTest();
              },
              icon: const Icon(Icons.notifications_outlined),
              label: const Text('Testar notificações'),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoBanner extends StatelessWidget {
  const _InfoBanner(
      {required this.icon, required this.text, this.urgent = false});

  final IconData icon;
  final String text;
  final bool urgent;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        // Cores do tema mantêm o banner legível tanto no claro quanto no escuro.
        color: urgent ? scheme.errorContainer : scheme.secondaryContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(children: [
        Icon(icon,
            size: 32,
            color:
                urgent ? scheme.onErrorContainer : scheme.onSecondaryContainer),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              color: urgent
                  ? scheme.onErrorContainer
                  : scheme.onSecondaryContainer,
            ),
          ),
        )
      ]),
    );
  }
}

class _PlanAction extends StatelessWidget {
  const _PlanAction(
      {required this.icon, required this.title, required this.subtitle});

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        minTileHeight: 76,
        leading: Icon(icon, size: 32),
        title: Text(title),
        subtitle: Text(subtitle),
        onTap: () => ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('$title selecionado'))),
      ),
    );
  }
}
