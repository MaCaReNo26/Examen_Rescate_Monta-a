import 'package:flutter/material.dart';
import '../models/rescue_models.dart';
import '../providers/rescue_controller.dart';

class ChatPanelWidget extends StatefulWidget {
  final RescueController controller;

  const ChatPanelWidget({super.key, required this.controller});

  @override
  State<ChatPanelWidget> createState() => _ChatPanelWidgetState();
}

class _ChatPanelWidgetState extends State<ChatPanelWidget> {
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  String _formatWhatsAppDate(DateTime date) {
    const days = [
      'lunes',
      'martes',
      'miércoles',
      'jueves',
      'viernes',
      'sábado',
      'domingo'
    ];
    final dayName = days[date.weekday - 1];
    final d = date.day.toString().padLeft(2, '0');
    final m = date.month.toString().padLeft(2, '0');
    return '$dayName $d/$m/${date.year}';
  }

  String _formatHour(DateTime date) {
    final h = date.hour.toString().padLeft(2, '0');
    final min = date.minute.toString().padLeft(2, '0');
    return '$h:$min';
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  Future<void> _send() async {
    final msg = _textController.text;
    _textController.clear();
    await widget.controller.sendChatMessage(msg);
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent + 100,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final messages = widget.controller.messages;
    final myRole =
        widget.controller.currentRole == UserRole.climber ? 'climber' : 'rescuer';

    return Column(
      children: [
        Expanded(
          child: messages.isEmpty
              ? const Center(child: Text('Sin mensajes aún. Escribe para iniciar comunicación.'))
              : ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(12),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final msg = messages[index];
                    final showDateHeader = index == 0 ||
                        !_isSameDay(messages[index - 1].createdAt, msg.createdAt);

                    return Column(
                      children: [
                        if (showDateHeader)
                          Container(
                            margin: const EdgeInsets.symmetric(vertical: 8),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(
                              color: Theme.of(context)
                                  .colorScheme
                                  .surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              _formatWhatsAppDate(msg.createdAt),
                              style: const TextStyle(
                                  fontSize: 12, fontWeight: FontWeight.w600),
                            ),
                          ),
                        _buildBubble(context, msg, myRole),
                      ],
                    );
                  },
                ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _textController,
                    decoration: const InputDecoration(
                      hintText: 'Escribir mensaje en tiempo real...',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    onSubmitted: (_) => _send(),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: _send,
                  child: const Icon(Icons.send),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBubble(BuildContext context, ChatMessage msg, String myRole) {
    if (msg.senderRole == 'system') {
      final isEmergency = msg.isAlert;
      return Container(
        width: double.infinity,
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isEmergency
              ? Colors.red.shade900.withValues(alpha: 0.9)
              : Colors.amber.withValues(alpha: 0.25),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isEmergency ? Colors.redAccent : Colors.amber,
            width: 1.5,
          ),
        ),
        child: Column(
          children: [
            Text(
              isEmergency ? 'ALERTA DE EMERGENCIA DEL SISTEMA' : 'AVISO DEL SISTEMA',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 11,
                color: isEmergency ? Colors.white : null,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              msg.content,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: isEmergency ? Colors.white : null,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _formatHour(msg.createdAt),
              style: TextStyle(
                fontSize: 11,
                color: isEmergency ? Colors.white70 : null,
              ),
            ),
          ],
        ),
      );
    }

    final isMine = msg.senderRole == myRole;
    final isClimber = msg.senderRole == 'climber';
    final bubbleColor = isClimber
        ? Colors.blue.withValues(alpha: 0.18)
        : Colors.red.withValues(alpha: 0.18);

    return Align(
      alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 290),
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: bubbleColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isClimber ? Colors.blue : Colors.red,
            width: 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              msg.senderName,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: isClimber ? Colors.blue.shade700 : Colors.red.shade700,
              ),
            ),
            const SizedBox(height: 4),
            Text(msg.content),
            const SizedBox(height: 4),
            Align(
              alignment: Alignment.bottomRight,
              child: Text(
                _formatHour(msg.createdAt),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ],
        ),
      ),
    );
  }
}