import 'package:flutter/material.dart';

class ImageQuestionBar extends StatefulWidget {
  final bool isLoading;
  final void Function(String question) onAsk;

  const ImageQuestionBar({
    super.key,
    required this.isLoading,
    required this.onAsk,
  });

  @override
  State<ImageQuestionBar> createState() => _ImageQuestionBarState();
}

class _ImageQuestionBarState extends State<ImageQuestionBar> {
  final TextEditingController _controller = TextEditingController();

  static const List<String> _suggestions = [
    '¿Cuánto podría costar esta pieza?',
    '¿Cómo se cuida esta artesanía?',
    '¿Es auténtica o industrial?',
    '¿Para qué ocasión es apropiada?',
  ];

  void _sendQuestion(String question) {
    final cleanQuestion = question.trim();

    if (cleanQuestion.isEmpty || widget.isLoading) return;

    widget.onAsk(cleanQuestion);
    _controller.clear();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 4,
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: 44,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                itemCount: _suggestions.length,
                separatorBuilder: (_, __) => const SizedBox(width: 6),
                itemBuilder: (context, index) {
                  final suggestion = _suggestions[index];

                  return ActionChip(
                    label: Text(
                      suggestion,
                      style: const TextStyle(fontSize: 12),
                    ),
                    onPressed: widget.isLoading
                        ? null
                        : () => _sendQuestion(suggestion),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      enabled: !widget.isLoading,
                      textInputAction: TextInputAction.send,
                      decoration: InputDecoration(
                        hintText: widget.isLoading
                            ? 'Analizando imagen...'
                            : 'Pregunta algo sobre esta artesanía...',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                      ),
                      onSubmitted: _sendQuestion,
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: widget.isLoading
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(
                            Icons.send_rounded,
                            color: Colors.teal,
                          ),
                    onPressed: widget.isLoading
                        ? null
                        : () => _sendQuestion(_controller.text),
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