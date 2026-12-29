// Shared look for the whole app: minimal, light background, one blue accent,
// yellow only for money actions (Top up, Pay).
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'db.dart';

const kBlue = Color(0xFF0A3D91);
const kYellow = Color(0xFFFFC20E);
const kInk = Color(0xFF111827);
const kMuted = Color(0xFF6B7280);
const kBg = Color(0xFFF7F7F5);
const kLine = Color(0xFFE8E8E4);
const kSoftBlue = Color(0xFFEEF3FB);
const kGreen = Color(0xFF15803D);
const kSoftGreen = Color(0xFFEAF6EE);
const kRed = Color(0xFFB91C1C);
const kSoftRed = Color(0xFFFCEDED);
const kSoftYellow = Color(0xFFFFF6DB);

ThemeData appTheme() {
  return ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: kBlue,
      primary: kBlue,
      secondary: kYellow,
      surface: Colors.white,
    ),
    scaffoldBackgroundColor: kBg,
  );
}

PreferredSizeWidget minimalBar(String title, {List<Widget>? actions}) {
  return AppBar(
    backgroundColor: kBg,
    surfaceTintColor: kBg,
    elevation: 0,
    scrolledUnderElevation: 0,
    foregroundColor: kInk,
    centerTitle: false,
    title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 20, color: kInk)),
    actions: actions,
  );
}

/// White rounded box with a thin border. Used for every card in the app.
class Panel extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color color;
  const Panel({super.key, required this.child, this.padding = const EdgeInsets.all(18), this.color = Colors.white});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: kLine),
      ),
      child: child,
    );
  }
}

/// Small grey heading above a section, e.g. "AVAILABLE TRIPS".
class Label extends StatelessWidget {
  final String text;
  const Label(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 22, 4, 10),
      child: Text(text.toUpperCase(),
          style: const TextStyle(fontSize: 12, letterSpacing: 1.2, fontWeight: FontWeight.w600, color: kMuted)),
    );
  }
}

InputDecoration field(String label, {IconData? icon}) {
  final border = OutlineInputBorder(
    borderRadius: BorderRadius.circular(14),
    borderSide: const BorderSide(color: kLine),
  );
  return InputDecoration(
    labelText: label,
    prefixIcon: icon == null ? null : Icon(icon, color: kMuted, size: 20),
    filled: true,
    fillColor: Colors.white,
    border: border,
    enabledBorder: border,
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: kBlue, width: 1.5),
    ),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
  );
}

class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Color color;
  final Color foreground;
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.color = kBlue,
    this.foreground = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    final style = FilledButton.styleFrom(
      backgroundColor: color,
      foregroundColor: foreground,
      minimumSize: const Size.fromHeight(54),
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
    );
    if (icon == null) {
      return FilledButton(onPressed: onPressed, style: style, child: Text(label));
    }
    return FilledButton.icon(onPressed: onPressed, style: style, icon: Icon(icon, size: 20), label: Text(label));
  }
}

class SecondaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Color foreground;
  const SecondaryButton({super.key, required this.label, required this.onPressed, this.icon, this.foreground = kInk});

  @override
  Widget build(BuildContext context) {
    final style = OutlinedButton.styleFrom(
      foregroundColor: foreground,
      backgroundColor: Colors.white,
      minimumSize: const Size.fromHeight(54),
      side: const BorderSide(color: kLine),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
    );
    if (icon == null) {
      return OutlinedButton(onPressed: onPressed, style: style, child: Text(label));
    }
    return OutlinedButton.icon(onPressed: onPressed, style: style, icon: Icon(icon, size: 20), label: Text(label));
  }
}

class StatusPill extends StatelessWidget {
  final String text;
  final Color fg;
  final Color bg;
  const StatusPill(this.text, {super.key, this.fg = kBlue, this.bg = kSoftBlue});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(999)),
      child: Text(text, style: TextStyle(color: fg, fontSize: 12, fontWeight: FontWeight.w600)),
    );
  }
}

/// Rounded square with an icon, used at the start of list rows.
class IconTile extends StatelessWidget {
  final IconData icon;
  final Color fg;
  final Color bg;
  final double size;
  const IconTile(this.icon, {super.key, this.fg = kBlue, this.bg = kSoftBlue, this.size = 44});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(14)),
      child: Icon(icon, color: fg, size: size * 0.5),
    );
  }
}

/// One row inside a Panel: icon, title, subtitle and something on the right.
class RowItem extends StatelessWidget {
  final Widget leading;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  const RowItem({super.key, required this.leading, required this.title, this.subtitle, this.trailing, this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(children: [
          leading,
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: kInk)),
              if (subtitle != null) ...[
                const SizedBox(height: 2),
                Text(subtitle!, style: const TextStyle(fontSize: 13, color: kMuted)),
              ],
            ]),
          ),
          if (trailing != null) trailing!,
        ]),
      ),
    );
  }
}

/// Label on the left, value on the right. Used in receipts and trip details.
class InfoLine extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;
  const InfoLine(this.label, this.value, {super.key, this.bold = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: const TextStyle(color: kMuted, fontSize: 14)),
        const SizedBox(width: 16),
        Expanded(
          child: Text(value,
              textAlign: TextAlign.right,
              style: TextStyle(
                  color: kInk, fontSize: bold ? 17 : 14, fontWeight: bold ? FontWeight.w700 : FontWeight.w500)),
        ),
      ]),
    );
  }
}

/// From and To shown with two dots and a line between them.
class RouteView extends StatelessWidget {
  final String from;
  final String to;
  const RouteView({super.key, required this.from, required this.to});

  @override
  Widget build(BuildContext context) {
    Widget dot(bool filled) => Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: filled ? kBlue : Colors.white,
            shape: BoxShape.circle,
            border: Border.all(color: kBlue, width: 2.5),
          ),
        );
    const textStyle = TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: kInk);
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Column(children: [
          dot(false),
          Container(width: 2, height: 26, color: kLine),
          dot(true),
        ]),
      ),
      const SizedBox(width: 14),
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(from, style: textStyle),
          const SizedBox(height: 20),
          Text(to, style: textStyle),
        ]),
      ),
    ]);
  }
}

class EmptyNote extends StatelessWidget {
  final String text;
  const EmptyNote(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 18),
      child: Center(child: Text(text, style: const TextStyle(color: kMuted))),
    );
  }
}

Widget sheetHandle() => Center(
      child: Container(
        width: 40,
        height: 4,
        margin: const EdgeInsets.only(bottom: 18),
        decoration: BoxDecoration(color: kLine, borderRadius: BorderRadius.circular(4)),
      ),
    );

/// Top up sheet (simulated, no real bank). Used on Passenger home and when
/// the balance is not enough to pay.
Future<void> showTopUpSheet(BuildContext context) async {
  final amount = await showModalBottomSheet<double>(
    context: context,
    backgroundColor: Colors.white,
    showDragHandle: false,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          sheetHandle(),
          const Text('Top up wallet', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: kInk)),
          const SizedBox(height: 4),
          const Text('Simulated top up. No real money is used.', style: TextStyle(color: kMuted)),
          const SizedBox(height: 18),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 2.6,
            children: [5, 10, 20, 50]
                .map((a) => OutlinedButton(
                      onPressed: () => Navigator.pop(ctx, a.toDouble()),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: kInk,
                        side: const BorderSide(color: kLine),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      child: Text('RM $a', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                    ))
                .toList(),
          ),
        ]),
      ),
    ),
  );
  if (amount == null) return;
  final bal = await topUp(amount);
  if (context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      behavior: SnackBarBehavior.floating,
      content: Text('Top up successful. New balance: ${rm(bal)}'),
    ));
  }
}

/// Track Driver is a coming soon feature (not built yet).
void showTrackDriver(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          sheetHandle(),
          const IconTile(Icons.map_outlined, size: 60),
          const SizedBox(height: 14),
          const Text('Track driver', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: kInk)),
          const SizedBox(height: 6),
          const Text('Coming soon: live driver tracking will be available in a future update.',
              textAlign: TextAlign.center, style: TextStyle(color: kMuted)),
          const SizedBox(height: 20),
          PrimaryButton(label: 'OK', onPressed: () => Navigator.pop(ctx)),
        ]),
      ),
    ),
  );
}

/// Track Driver row with a "Coming soon" pill.
class TrackDriverTile extends StatelessWidget {
  const TrackDriverTile({super.key});

  @override
  Widget build(BuildContext context) {
    return Panel(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      child: RowItem(
        leading: const IconTile(Icons.location_on_outlined),
        title: 'Track driver',
        subtitle: 'See where your driver is',
        trailing: const StatusPill('Coming soon', fg: Color(0xFF8A6100), bg: kSoftYellow),
        onTap: () => showTrackDriver(context),
      ),
    );
  }
}

/// Simple message dialog for errors and edge cases.
void showMessage(BuildContext context, String title, String msg, {bool error = true}) {
  showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      icon: IconTile(error ? Icons.error_outline : Icons.info_outline,
          fg: error ? kRed : kBlue, bg: error ? kSoftRed : kSoftBlue, size: 52),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700, color: kInk)),
      content: Text(msg, textAlign: TextAlign.center, style: const TextStyle(color: kMuted)),
      actions: [PrimaryButton(label: 'OK', onPressed: () => Navigator.pop(ctx))],
    ),
  );
}

/// Top of both home screens: avatar, name, role and a Log out button.
class HomeHeader extends StatelessWidget {
  final String name;
  final String role;
  const HomeHeader({super.key, required this.name, required this.role});

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      CircleAvatar(
        radius: 22,
        backgroundColor: kSoftBlue,
        child: Text(name.isEmpty ? '?' : name[0].toUpperCase(),
            style: const TextStyle(color: kBlue, fontWeight: FontWeight.w700, fontSize: 18)),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Hi, $name', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: kInk)),
          Text(role, style: const TextStyle(color: kMuted, fontSize: 13)),
        ]),
      ),
      IconButton(
        tooltip: 'Log out',
        style: IconButton.styleFrom(backgroundColor: Colors.white, side: const BorderSide(color: kLine)),
        icon: const Icon(Icons.logout_rounded, color: kInk, size: 20),
        onPressed: () => FirebaseAuth.instance.signOut(),
      ),
    ]);
  }
}

