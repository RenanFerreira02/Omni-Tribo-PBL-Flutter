import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../components/shared_components.dart';
import '../repositories/address_repository.dart';
import '../repositories/missions_repository.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

class CreateMissionScreen extends StatefulWidget {
  final ValueChanged<int> onTabTap;

  const CreateMissionScreen({super.key, required this.onTabTap});

  @override
  State<CreateMissionScreen> createState() => _CreateMissionScreenState();
}

class _CreateMissionScreenState extends State<CreateMissionScreen> {
  int _step = 1;
  bool _publishing = false;
  String _selectedTag = 'Entrega';
  final _titleController = TextEditingController();
  final _originCepController = TextEditingController();
  final _destCepController = TextEditingController();

  String _originAddress = '';
  String _originError = '';
  bool _loadingOrigin = false;

  String _destAddress = '';
  String _destError = '';
  bool _loadingDest = false;

  final _addressRepo = AddressRepository();

  @override
  void dispose() {
    _titleController.dispose();
    _originCepController.dispose();
    _destCepController.dispose();
    super.dispose();
  }

  Future<void> _lookupCep(String cep, {required bool isOrigin}) async {
    final digits = cep.replaceAll(RegExp(r'\D'), '');
    if (digits.length != 8) {
      setState(() {
        if (isOrigin) {
          _originError = 'CEP deve ter 8 dígitos';
        } else {
          _destError = 'CEP deve ter 8 dígitos';
        }
      });
      return;
    }
    setState(() {
      if (isOrigin) {
        _loadingOrigin = true; _originAddress = ''; _originError = '';
      } else {
        _loadingDest = true; _destAddress = ''; _destError = '';
      }
    });
    final result = await _addressRepo.getAddress(digits);
    if (!mounted) return;
    setState(() {
      if (isOrigin) {
        _loadingOrigin = false;
        if (result != null) {
          _originAddress = result.fullAddress();
        } else {
          _originError = 'CEP não encontrado. Verifique e tente novamente.';
        }
      } else {
        _loadingDest = false;
        if (result != null) {
          _destAddress = result.fullAddress();
        } else {
          _destError = 'CEP não encontrado. Verifique e tente novamente.';
        }
      }
    });
  }

  void _publish() {
    if (_publishing) return;
    _publishing = true;

    FocusScope.of(context).unfocus();

    final parts = [
      if (_originAddress.isNotEmpty) _originAddress,
      if (_destAddress.isNotEmpty) _destAddress,
    ];
    final subtitle = parts.isEmpty ? '—' : parts.join(' → ');

    context.read<MissionsRepository>().addMission(
      tag: _selectedTag,
      title: _titleController.text.trim().isEmpty ? 'Nova missão' : _titleController.text.trim(),
      subtitle: subtitle,
      xp: 320,
      brl: '22',
      time: '—',
    );

    Navigator.of(context).pop();
    widget.onTabTap(1);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: paper,
      appBar: OmniTopBar(
        title: 'Nova Missão',
        onBack: _step == 1 ? () => Navigator.of(context).pop() : () => setState(() => _step = 1),
      ),
      body: Column(
        children: [
          // Stepper bar
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Row(
              children: List.generate(3, (i) {
                final n = i + 1;
                return Expanded(
                  child: Container(
                    height: 4,
                    margin: EdgeInsets.only(right: i < 2 ? 6 : 0),
                    decoration: BoxDecoration(
                      color: n <= _step ? greenPrimary : line,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                );
              }),
            ),
          ),
          Divider(height: 1, thickness: 1, color: line),

          // Scrollable content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: _step == 1 ? _Step1Content(selectedTag: _selectedTag, onTagSelected: (t) => setState(() => _selectedTag = t)) : _Step2Content(
                titleController: _titleController,
                originCepController: _originCepController,
                onOriginSearch: () => _lookupCep(_originCepController.text, isOrigin: true),
                originAddress: _originAddress,
                originError: _originError,
                isLoadingOrigin: _loadingOrigin,
                destCepController: _destCepController,
                onDestSearch: () => _lookupCep(_destCepController.text, isOrigin: false),
                destAddress: _destAddress,
                destError: _destError,
                isLoadingDest: _loadingDest,
              ),
            ),
          ),

          // Bottom CTA
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: line)),
            ),
            padding: EdgeInsets.fromLTRB(14, 14, 14, 14 + MediaQuery.of(context).padding.bottom),
            child: Row(
              children: [
                GestureDetector(
                  onTap: _step == 1 ? () => Navigator.of(context).pop() : () => setState(() => _step = 1),
                  child: Container(
                    width: 100,
                    height: 48,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: line, width: 1.5),
                    ),
                    alignment: Alignment.center,
                    child: const Text('Voltar', style: TextStyle(color: ink70, fontSize: 14, fontWeight: FontWeight.w600)),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: GestureDetector(
                    onTap: _step == 1 ? () => setState(() => _step = 2) : _publish,
                    child: Container(
                      height: 48,
                      decoration: BoxDecoration(
                        color: greenPrimary,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        _step == 1 ? 'Continuar' : 'Publicar missão',
                        style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold),
                      ),
                    ),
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

// ── Step 1 ────────────────────────────────────────────────────────────────────

class _Step1Content extends StatelessWidget {
  final String selectedTag;
  final ValueChanged<String> onTagSelected;

  const _Step1Content({required this.selectedTag, required this.onTagSelected});

  @override
  Widget build(BuildContext context) {
    const categories = [
      (Icons.track_changes_outlined, 'Entrega', 'Levar algo a alguém', 'Entrega'),
      (Icons.inventory_2_outlined, 'Coleta', 'Recolher materiais', 'Coleta'),
      (Icons.groups_outlined, 'Mutirão', 'Ação coletiva da tribo', 'Tribo'),
      (Icons.bolt_outlined, 'Ajuda', 'Assistência pontual', 'Ajuda'),
    ];

    final rows = [categories.take(2).toList(), categories.skip(2).toList()];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Qual tipo de missão?', style: TextStyle(color: ink, fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        const Text('Escolha a categoria que melhor descreve sua missão.', style: TextStyle(color: ink70, fontSize: 13)),
        const SizedBox(height: 16),
        ...rows.map((row) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: row.map((cat) {
                  final (icon, label, sub, tag) = cat;
                  final selected = tag == selectedTag;
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => onTagSelected(tag),
                      child: Container(
                        height: 110,
                        margin: row.indexOf(cat) == 0 ? const EdgeInsets.only(right: 5) : const EdgeInsets.only(left: 5),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: selected ? greenLight : Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: selected ? greenPrimary : line, width: 1.5),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: selected ? greenPrimary : greenLight,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(icon, color: selected ? Colors.white : greenPrimary, size: 20),
                            ),
                            const SizedBox(height: 8),
                            Text(label, style: const TextStyle(color: ink, fontSize: 14, fontWeight: FontWeight.bold)),
                            Text(sub, style: const TextStyle(color: ink70, fontSize: 11)),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            )),
        const SizedBox(height: 8),
        const Text('SUGESTÕES', style: AppTextStyles.sectionLabel),
        const SizedBox(height: 8),
        _SuggestionRow(text: 'Coletar óleo usado para reciclagem'),
        const SizedBox(height: 8),
        _SuggestionRow(text: 'Ajudar com compras para idosos'),
      ],
    );
  }
}

class _SuggestionRow extends StatelessWidget {
  final String text;
  const _SuggestionRow({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: line),
      ),
      child: Row(
        children: [
          const Icon(Icons.bolt, color: amber, size: 16),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: const TextStyle(color: ink, fontSize: 13))),
          const Icon(Icons.add, color: ink50, size: 16),
        ],
      ),
    );
  }
}

// ── Step 2 ────────────────────────────────────────────────────────────────────

class _Step2Content extends StatelessWidget {
  final TextEditingController titleController;
  final TextEditingController originCepController;
  final VoidCallback onOriginSearch;
  final String originAddress;
  final String originError;
  final bool isLoadingOrigin;
  final TextEditingController destCepController;
  final VoidCallback onDestSearch;
  final String destAddress;
  final String destError;
  final bool isLoadingDest;

  const _Step2Content({
    required this.titleController,
    required this.originCepController,
    required this.onOriginSearch,
    required this.originAddress,
    required this.originError,
    required this.isLoadingOrigin,
    required this.destCepController,
    required this.onDestSearch,
    required this.destAddress,
    required this.destError,
    required this.isLoadingDest,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Detalhes da missão', style: TextStyle(color: ink, fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        const Text('Informe o título, origem e destino.', style: TextStyle(color: ink70, fontSize: 13)),
        const SizedBox(height: 16),

        _FormLabel('TÍTULO'),
        TextField(
          controller: titleController,
          decoration: InputDecoration(
            hintText: 'Ex: Entregar encomenda para vizinha',
            hintStyle: const TextStyle(color: ink50, fontSize: 14),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: line)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: greenPrimary)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: line)),
            filled: true,
            fillColor: Colors.white,
          ),
        ),

        const SizedBox(height: 12),
        _FormLabel('CEP DE ORIGEM'),
        _CepRow(controller: originCepController, onSearch: onOriginSearch),
        _AddressResult(address: originAddress, error: originError, isLoading: isLoadingOrigin),

        const SizedBox(height: 12),
        _FormLabel('CEP DE DESTINO'),
        _CepRow(controller: destCepController, onSearch: onDestSearch),
        _AddressResult(address: destAddress, error: destError, isLoading: isLoadingDest),

        const SizedBox(height: 12),
        _FormLabel('RECOMPENSA AUTOMÁTICA'),
        Row(
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: line)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [
                  Text('XP', style: TextStyle(color: ink70, fontSize: 11)),
                  Text('+ 320', style: TextStyle(color: amber, fontSize: 18, fontWeight: FontWeight.bold)),
                ]),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: line)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [
                  Text('Pagamento', style: TextStyle(color: ink70, fontSize: 11)),
                  Text('R\$ 22', style: TextStyle(color: ink, fontSize: 18, fontWeight: FontWeight.bold)),
                ]),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}

class _FormLabel extends StatelessWidget {
  final String text;
  const _FormLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(text, style: AppTextStyles.sectionLabel),
    );
  }
}

class _CepRow extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onSearch;

  const _CepRow({required this.controller, required this.onSearch});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(8)],
            onSubmitted: (_) => onSearch(),
            decoration: InputDecoration(
              hintText: '00000-000',
              hintStyle: const TextStyle(color: ink50, fontSize: 14),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: line)),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: greenPrimary)),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: line)),
              filled: true,
              fillColor: Colors.white,
            ),
          ),
        ),
        const SizedBox(width: 8),
        GestureDetector(
          onTap: onSearch,
          child: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(color: greenPrimary, borderRadius: BorderRadius.circular(12)),
            child: const Icon(Icons.search, color: Colors.white, size: 20),
          ),
        ),
      ],
    );
  }
}

class _AddressResult extends StatelessWidget {
  final String address;
  final String error;
  final bool isLoading;

  const _AddressResult({required this.address, required this.error, required this.isLoading});

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Row(
          children: const [
            SizedBox(width: 14, height: 14, child: CircularProgressIndicator(color: greenPrimary, strokeWidth: 2)),
            SizedBox(width: 8),
            Text('Buscando endereço...', style: TextStyle(color: ink70, fontSize: 12)),
          ],
        ),
      );
    }
    if (address.isNotEmpty) {
      return Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Text(address, style: const TextStyle(color: greenDark, fontSize: 12)),
      );
    }
    if (error.isNotEmpty) {
      return Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Text(error, style: const TextStyle(color: coral, fontSize: 12)),
      );
    }
    return const SizedBox.shrink();
  }
}

void openCreateMission(BuildContext context, ValueChanged<int> onTabTap) {
  Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => CreateMissionScreen(onTabTap: onTabTap),
    ),
  );
}
