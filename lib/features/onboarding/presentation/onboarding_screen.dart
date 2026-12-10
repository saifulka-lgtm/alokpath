import 'package:flutter/material.dart';

import 'package:alokpath/l10n/onboarding_strings.dart';

/// প্রথমবার অ্যাপ খুললে ৪টি ছোট স্বাগত-পাতা।
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.onDone});

  /// শেষ পাতায় "শুরু করুন" বা যেকোনো পাতায় "এড়িয়ে যান" চাপলে।
  final VoidCallback onDone;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const List<IconData> _icons = <IconData>[
    Icons.wb_twilight,
    Icons.apps,
    Icons.lock_outline,
    Icons.verified_outlined,
  ];

  final PageController _controller = PageController();
  int _page = 0;

  bool get _isLast => _page == OnboardingStrings.titles.length - 1;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _next() {
    if (_isLast) {
      widget.onDone();
    } else {
      _controller.nextPage(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    }
  }

  Widget _pageContent(BuildContext context, int i) {
    final TextTheme text = Theme.of(context).textTheme;
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Icon(_icons[i], size: 72, color: Theme.of(context).colorScheme.primary),
          const SizedBox(height: 24),
          Text(
            OnboardingStrings.titles[i],
            key: Key('onb-title-$i'),
            textAlign: TextAlign.center,
            style: text.headlineSmall,
          ),
          const SizedBox(height: 16),
          for (final String line in OnboardingStrings.lines[i])
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(
                line,
                textAlign: TextAlign.center,
                style: text.bodyLarge,
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final int count = OnboardingStrings.titles.length;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Align(
              alignment: Alignment.centerRight,
              child: SizedBox(
                height: 48,
                child: _isLast
                    ? null
                    : TextButton(
                        key: const Key('onb-skip'),
                        onPressed: widget.onDone,
                        child: const Text(OnboardingStrings.skip),
                      ),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: count,
                onPageChanged: (int i) => setState(() => _page = i),
                itemBuilder: (BuildContext context, int i) =>
                    _pageContent(context, i),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                for (int i = 0; i < count; i++)
                  Container(
                    key: Key('onb-dot-$i'),
                    width: 8,
                    height: 8,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: i == _page
                          ? Theme.of(context).colorScheme.primary
                          : Theme.of(context).colorScheme.outlineVariant,
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  key: const Key('onb-next'),
                  onPressed: _next,
                  child: Text(
                    _isLast ? OnboardingStrings.start : OnboardingStrings.next,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}