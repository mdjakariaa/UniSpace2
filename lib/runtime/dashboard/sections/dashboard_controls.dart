part of 'package:unispace/app/unispace_runtime.dart';

mixin _DashboardControlsSection on _DashboardStateBase {
  Widget _tableCard({
    required List<String> headers,
    required List<int> flexes,
    required List<List<Widget>> rows,
  }) {
    return _SurfaceCard(
      padding: EdgeInsets.zero,
      clip: true,
      child: Column(
        children: [
          _tableRow(
            headers
                .map(
                  (h) => Text(
                    h.toUpperCase(),
                    style: _body(
                      size: 10.5,
                      color: AppPalette.text3,
                      weight: FontWeight.w800,
                    ).copyWith(letterSpacing: 0.8),
                  ),
                )
                .toList(),
            flexes,
            header: true,
          ),
          ...rows.map((r) => _tableRow(r, flexes)),
        ],
      ),
    );
  }

  Widget _tableRow(
    List<Widget> cells,
    List<int> flexes, {
    bool header = false,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: header ? AppPalette.surface2 : Colors.transparent,
        border: const Border(bottom: BorderSide(color: AppPalette.border)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: List.generate(
          cells.length,
          (i) => Expanded(
            flex: i < flexes.length ? flexes[i] : 1,
            child: Padding(
              padding: const EdgeInsets.only(right: 8),
              child: cells[i],
            ),
          ),
        ),
      ),
    );
  }

  Widget _statusFromText(String status, {String? activeLabel}) {
    final color = status == 'cancelled' || status == 'rejected'
        ? AppPalette.danger
        : status == 'completed' || status == 'released'
        ? AppPalette.accent
        : status == 'pending' || status == 'cancellation_pending'
        ? AppPalette.warn
        : AppPalette.accent3;
    final label = _statusLabel(status);
    return _statusPill(
      activeLabel != null && status == 'active'
          ? label.replaceFirst('Active', activeLabel)
          : label,
      color,
    );
  }

  Widget _emptyState(String title, String subtitle) => _SurfaceCard(
    padding: const EdgeInsets.all(28),
    child: Center(
      child: Column(
        children: [
          Text('📭', style: _body(size: 34)),
          const SizedBox(height: 10),
          _heading(title, size: 16),
          const SizedBox(height: 6),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: _body(color: AppPalette.text2),
          ),
        ],
      ),
    ),
  );

  Widget _pageHeader(String title, String subtitle) => Padding(
    padding: const EdgeInsets.only(bottom: 20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _heading(title, size: 22),
        const SizedBox(height: 4),
        Text(subtitle, style: _body(size: 14, color: AppPalette.text2)),
      ],
    ),
  );

  Widget _sectionHeader(
    String title, {
    String? action,
    VoidCallback? onAction,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: Row(
      children: [
        _heading(title, size: 17),
        const Spacer(),
        if (action != null)
          InkWell(
            onTap: onAction,
            child: Text(
              action,
              style: _body(
                size: 13,
                color: AppPalette.accent,
                weight: FontWeight.w700,
              ),
            ),
          ),
      ],
    ),
  );

  Widget _chips(
    List<String> values,
    String active,
    ValueChanged<String> onChanged,
  ) => Padding(
    padding: const EdgeInsets.only(bottom: 20),
    child: Wrap(
      spacing: 8,
      runSpacing: 8,
      children: values.map((v) {
        final selected = v == active;
        return InkWell(
          onTap: () => onChanged(v),
          borderRadius: BorderRadius.circular(20),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: selected
                  ? AppPalette.accent.withOpacity(0.18)
                  : AppPalette.surface2,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: selected ? AppPalette.accent : AppPalette.border,
              ),
            ),
            child: Text(
              v,
              style: _body(
                size: 12,
                color: selected ? AppPalette.accent : AppPalette.text2,
                weight: FontWeight.w700,
              ),
            ),
          ),
        );
      }).toList(),
    ),
  );

  Widget _responsiveGrid({
    required double minTileWidth,
    required double aspectRatio,
    required List<Widget> children,
    double bottom = 0,
  }) {
    return LayoutBuilder(
      builder: (context, c) {
        final count = math.max<int>(1, (c.maxWidth / minTileWidth).floor());
        if (count == 1) {
          return Padding(
            padding: EdgeInsets.only(bottom: bottom),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (int i = 0; i < children.length; i++)
                  Padding(
                    padding: EdgeInsets.only(
                      bottom: i == children.length - 1 ? 0 : 16,
                    ),
                    child: children[i],
                  ),
              ],
            ),
          );
        }
        return Padding(
          padding: EdgeInsets.only(bottom: bottom),
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: children.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: count,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: aspectRatio,
            ),
            itemBuilder: (_, i) => children[i],
          ),
        );
      },
    );
  }

  Widget _miniInfo(
    String label,
    String value, {
    Color? color,
    bool small = false,
  }) => Expanded(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: _body(size: 11, color: AppPalette.text2)),
        const SizedBox(height: 2),
        Text(
          value,
          style: GoogleFonts.plusJakartaSans(
            fontSize: small ? 13 : 20,
            fontWeight: FontWeight.w800,
            color: color ?? AppPalette.text,
          ),
        ),
      ],
    ),
  );

  Widget _tag(String tag) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
    decoration: BoxDecoration(
      color: AppPalette.surface2,
      borderRadius: BorderRadius.circular(7),
      border: Border.all(color: AppPalette.border),
    ),
    child: Text(
      tag,
      style: _body(size: 10, color: AppPalette.text2, weight: FontWeight.w600),
    ),
  );

  Widget _gradientButton(String text, VoidCallback? onTap) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(10),
    child: Opacity(
      opacity: onTap == null ? 0.55 : 1,
      child: Container(
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        decoration: BoxDecoration(
          gradient: AppPalette.mainGradient,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: _body(size: 13, color: Colors.white, weight: FontWeight.w800),
        ),
      ),
    ),
  );

  Widget _outlineButton(String text, VoidCallback onTap) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(10),
    child: Container(
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppPalette.border),
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: _body(
          size: 13,
          color: AppPalette.text2,
          weight: FontWeight.w700,
        ),
      ),
    ),
  );

  Widget _dangerOutlineButton(String text, VoidCallback onTap) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(10),
    child: Container(
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppPalette.danger.withOpacity(0.65)),
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: _body(
          size: 13,
          color: AppPalette.danger,
          weight: FontWeight.w800,
        ),
      ),
    ),
  );

  Widget _disabledButton(String text) => Container(
    alignment: Alignment.center,
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
    decoration: BoxDecoration(
      color: AppPalette.surface2,
      borderRadius: BorderRadius.circular(10),
    ),
    child: Text(
      text,
      style: _body(size: 13, color: AppPalette.text3, weight: FontWeight.w700),
    ),
  );

  Widget _actionButton(String text, Color color, VoidCallback onTap) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(8),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.14),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.24)),
      ),
      child: Text(
        text,
        style: _body(size: 12, color: color, weight: FontWeight.w800),
      ),
    ),
  );

  Widget _smallIcon(String text, {VoidCallback? onTap}) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(7),
    child: Container(
      width: 30,
      height: 30,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppPalette.surface2,
        borderRadius: BorderRadius.circular(7),
      ),
      child: Text(text, style: _body(size: 13, color: AppPalette.text2)),
    ),
  );

  Widget _iconAction(String text, {required VoidCallback onTap}) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(8),
    child: Container(
      width: 32,
      height: 32,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppPalette.surface2,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(text, style: _body(size: 14, color: AppPalette.text2)),
    ),
  );

  Widget _topIcon(String icon, {bool showDot = false, VoidCallback? onTap}) =>
      InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          width: 38,
          height: 38,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppPalette.surface2,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppPalette.border),
          ),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Text(icon, style: const TextStyle(fontSize: 16)),
              if (showDot)
                Positioned(
                  top: -4,
                  right: -5,
                  child: Container(
                    width: 7,
                    height: 7,
                    decoration: const BoxDecoration(
                      color: AppPalette.danger,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
            ],
          ),
        ),
      );

  Widget _avatar(String initials, {double size = 36, double radius = 10}) =>
      Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: AppPalette.mainGradient,
          borderRadius: BorderRadius.circular(radius),
        ),
        child: Text(
          initials,
          style: _body(
            size: size * .32,
            color: Colors.white,
            weight: FontWeight.w800,
          ),
        ),
      );

  Widget _userCell(String initials, String name, String email) => Row(
    children: [
      _avatar(initials, size: 32, radius: 8),
      const SizedBox(width: 10),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: _body(size: 13, weight: FontWeight.w700),
            ),
            Text(
              email,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: _body(size: 11, color: AppPalette.text2),
            ),
          ],
        ),
      ),
    ],
  );

  Widget _userMini(String initials, String name) => Row(
    children: [
      _avatar(initials, size: 32, radius: 8),
      const SizedBox(width: 10),
      Expanded(
        child: Text(
          name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: _body(size: 13),
        ),
      ),
    ],
  );

  Widget _twoLine(String title, String sub) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: _body(size: 13, weight: FontWeight.w700),
      ),
      const SizedBox(height: 2),
      Text(
        sub,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: _body(size: 11, color: AppPalette.text2),
      ),
    ],
  );

  Widget _plain(String text) => Text(
    text,
    maxLines: 2,
    overflow: TextOverflow.ellipsis,
    style: _body(size: 13, color: AppPalette.text2),
  );

  Widget _roleTag(String text, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(
      color: color.withOpacity(0.13),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      text,
      style: _body(size: 11, color: color, weight: FontWeight.w800),
    ),
  );

  Widget _statusPill(String text, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    constraints: const BoxConstraints(minWidth: 70),
    decoration: BoxDecoration(
      color: color.withOpacity(0.12),
      borderRadius: BorderRadius.circular(20),
    ),
    alignment: Alignment.center,
    child: Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      textAlign: TextAlign.center,
      style: _body(size: 11, color: color, weight: FontWeight.w800),
    ),
  );

  Widget _profileMetric(String value, String label) => Column(
    children: [
      Text(
        value,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 20,
          fontWeight: FontWeight.w800,
          color: AppPalette.accent,
        ),
      ),
      Text(label, style: _body(size: 11, color: AppPalette.text2)),
    ],
  );

  Widget _settingItem(
    String icon,
    String label,
    Color color, {
    bool danger = false,
    VoidCallback? onTap,
  }) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(10),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Text(icon, style: const TextStyle(fontSize: 17)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              label,
              style: _body(
                size: 14,
                color: danger ? AppPalette.danger : AppPalette.text,
              ),
            ),
          ),
          if (!danger) Text('›', style: _body(color: AppPalette.text3)),
        ],
      ),
    ),
  );

  Widget _fieldLabel(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(
      text.toUpperCase(),
      style: _body(
        size: 12,
        color: AppPalette.text2,
        weight: FontWeight.w800,
      ).copyWith(letterSpacing: .5),
    ),
  );

  Widget _fakeInput(String text, {bool muted = false}) => Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
    decoration: BoxDecoration(
      color: AppPalette.surface2,
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: AppPalette.border),
    ),
    child: Text(
      text,
      style: _body(size: 14, color: muted ? AppPalette.text3 : AppPalette.text),
    ),
  );

  Widget _textInput(
    TextEditingController controller,
    String hint, {
    TextInputType? keyboardType,
  }) => TextField(
    controller: controller,
    keyboardType: keyboardType,
    style: _body(size: 14),
    decoration: _inputDecoration(hint),
  );

  InputDecoration _inputDecoration(String hint) => InputDecoration(
    hintText: hint,
    hintStyle: _body(color: AppPalette.text3),
    filled: true,
    fillColor: AppPalette.surface2,
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppPalette.border),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppPalette.accent),
    ),
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
  );

  Widget _toast(String message) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
    decoration: BoxDecoration(
      color: AppPalette.surface,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: AppPalette.accent3.withOpacity(0.3)),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(.35),
          blurRadius: 26,
          offset: const Offset(0, 10),
        ),
      ],
    ),
    child: Text(
      message,
      style: _body(
        size: 13,
        color: AppPalette.accent3,
        weight: FontWeight.w700,
      ),
    ),
  );

  Widget _gradientText(
    String text, {
    double size = 18,
    FontWeight weight = FontWeight.w700,
  }) => ShaderMask(
    shaderCallback: (bounds) => AppPalette.mainGradient.createShader(bounds),
    child: Text(
      text,
      style: GoogleFonts.plusJakartaSans(
        fontSize: size,
        fontWeight: weight,
        color: Colors.white,
      ),
    ),
  );

  Widget _heading(String text, {double size = 18}) => Text(
    text,
    style: GoogleFonts.plusJakartaSans(
      fontSize: size,
      fontWeight: FontWeight.w800,
      color: AppPalette.text,
      height: 1.18,
    ),
  );

  TextStyle _body({
    double size = 14,
    Color color = AppPalette.text,
    FontWeight weight = FontWeight.w400,
    double height = 1.35,
  }) => GoogleFonts.dmSans(
    fontSize: size,
    color: color,
    fontWeight: weight,
    height: height,
  );
}
