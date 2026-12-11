import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Bordered surface. Every block of content in the app sits in one of these.
class Panel extends StatelessWidget {
  const Panel({
    super.key,
    required this.child,
    this.title,
    this.trailing,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
    this.expand = false,
    this.tint,
  });

  final Widget child;
  final String? title;
  final Widget? trailing;
  final EdgeInsets padding;
  final bool expand;
  final Color? tint;

  @override
  Widget build(BuildContext context) {
    final Widget body = Padding(padding: padding, child: child);
    return Container(
      decoration: BoxDecoration(
        color: tint ?? AppPalette.surface,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: AppPalette.hairline),
      ),
      child: Column(
        mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (title != null)
            Container(
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 10, AppSpacing.md, 10),
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: AppPalette.hairline)),
              ),
              child: Row(
                children: <Widget>[
                  Expanded(child: MicroLabel(title!)),
                  if (trailing != null) trailing!,
                ],
              ),
            ),
          if (expand) Expanded(child: body) else body,
        ],
      ),
    );
  }
}

class MicroLabel extends StatelessWidget {
  const MicroLabel(this.text, {super.key, this.color});

  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: AppType.micro.copyWith(color: color ?? AppPalette.textMuted),
    );
  }
}

class Hairline extends StatelessWidget {
  const Hairline({super.key, this.vertical = false, this.color});

  final bool vertical;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final Color line = color ?? AppPalette.hairline;
    return vertical
        ? Container(width: 1, color: line)
        : Container(height: 1, color: line);
  }
}

enum ActionTone { primary, outline, quiet }

class ActionButton extends StatefulWidget {
  const ActionButton({
    super.key,
    required this.label,
    this.onPressed,
    this.tone = ActionTone.primary,
    this.icon,
    this.dense = false,
    this.expand = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final ActionTone tone;
  final IconData? icon;
  final bool dense;
  final bool expand;

  @override
  State<ActionButton> createState() => _ActionButtonState();
}

class _ActionButtonState extends State<ActionButton> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final bool enabled = widget.onPressed != null;
    late final Color bg;
    late final Color fg;
    late final Border? border;

    switch (widget.tone) {
      case ActionTone.primary:
        bg = enabled
            ? (_hover ? const Color(0xFFFF8352) : AppPalette.accent)
            : Colors.transparent;
        fg = enabled ? AppPalette.ink : AppPalette.textMuted;
        border = enabled ? null : Border.all(color: AppPalette.hairline);
      case ActionTone.outline:
        bg = _hover ? AppPalette.surfaceRaised : Colors.transparent;
        fg = _hover ? AppPalette.textPrimary : AppPalette.textSecondary;
        border = Border.all(color: _hover ? AppPalette.hairlineStrong : AppPalette.hairline);
      case ActionTone.quiet:
        bg = _hover ? AppPalette.surfaceRaised : Colors.transparent;
        fg = _hover ? AppPalette.textPrimary : AppPalette.textMuted;
        border = null;
    }

    return MouseRegion(
      cursor: enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        onTap: widget.onPressed,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 110),
          height: widget.dense ? 28 : 36,
          width: widget.expand ? double.infinity : null,
          padding: EdgeInsets.symmetric(horizontal: widget.dense ? AppSpacing.sm : AppSpacing.lg),
          decoration: BoxDecoration(color: bg, border: border, borderRadius: BorderRadius.circular(3)),
          child: Row(
            mainAxisSize: widget.expand ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              if (widget.icon != null) ...<Widget>[
                Icon(widget.icon, size: widget.dense ? 13 : 15, color: fg),
                const SizedBox(width: AppSpacing.sm),
              ],
              Text(
                widget.label,
                style: TextStyle(
                  fontFamily: AppType.sans,
                  fontSize: widget.dense ? 11.5 : 12.5,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.2,
                  color: fg,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class Segmented extends StatelessWidget {
  const Segmented({super.key, required this.options, required this.selected, required this.onSelected});

  final List<String> options;
  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: AppPalette.hairline),
        borderRadius: BorderRadius.circular(3),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          for (int i = 0; i < options.length; i++)
            GestureDetector(
              onTap: () => onSelected(options[i]),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 7),
                decoration: BoxDecoration(
                  color: options[i] == selected ? AppPalette.surfaceRaised : Colors.transparent,
                  border: i == 0
                      ? null
                      : const Border(left: BorderSide(color: AppPalette.hairline)),
                ),
                child: Text(
                  options[i],
                  style: AppType.numeric(
                    11.5,
                    color: options[i] == selected ? AppPalette.textPrimary : AppPalette.textMuted,
                    weight: FontWeight.w500,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class StatusDot extends StatefulWidget {
  const StatusDot({super.key, required this.active, this.color = AppPalette.accent});

  final bool active;
  final Color color;

  @override
  State<StatusDot> createState() => _StatusDotState();
}

class _StatusDotState extends State<StatusDot> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void initState() {
    super.initState();
    if (widget.active) _controller.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(covariant StatusDot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active && !_controller.isAnimating) {
      _controller.repeat(reverse: true);
    } else if (!widget.active && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: widget.active
          ? Tween<double>(begin: 0.35, end: 1).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut))
          : const AlwaysStoppedAnimation<double>(1),
      child: Container(
        width: 6,
        height: 6,
        decoration: BoxDecoration(
          color: widget.active ? widget.color : AppPalette.textMuted,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}

/// Empty / error surface with an optional action, used instead of blank space.
class StateNote extends StatelessWidget {
  const StateNote({super.key, required this.title, this.body, this.action, this.tone = ActionTone.outline});

  final String title;
  final String? body;
  final Widget? action;
  final ActionTone tone;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(width: 24, height: 1, color: tone == ActionTone.primary ? AppPalette.accent : AppPalette.hairlineStrong),
            const SizedBox(height: AppSpacing.md),
            Text(title, textAlign: TextAlign.center, style: AppType.bodyStrong),
            if (body != null) ...<Widget>[
              const SizedBox(height: AppSpacing.xs),
              Text(body!, textAlign: TextAlign.center, style: AppType.body.copyWith(color: AppPalette.textMuted)),
            ],
            if (action != null) ...<Widget>[
              const SizedBox(height: AppSpacing.lg),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}

class LoadingBars extends StatefulWidget {
  const LoadingBars({super.key, this.rows = 6});

  final int rows;

  @override
  State<LoadingBars> createState() => _LoadingBarsState();
}

class _LoadingBarsState extends State<LoadingBars> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (BuildContext context, Widget? child) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            for (int i = 0; i < widget.rows; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: Opacity(
                  opacity: 0.25 + 0.45 * (0.5 + 0.5 * ((_controller.value + i * 0.13) % 1.0) * (1 - ((_controller.value + i * 0.13) % 1.0)) * 4),
                  child: Container(
                    height: 26,
                    decoration: BoxDecoration(
                      color: AppPalette.surfaceRaised,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
