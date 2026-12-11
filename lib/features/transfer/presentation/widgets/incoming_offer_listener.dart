import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/usecase/usecase.dart';
import '../../domain/entities/pairing.dart';
import '../../domain/entities/transfer_view.dart';
import '../../domain/usecases/transfer_usecases.dart';
import '../providers/transfer_providers.dart';
import 'incoming_offer_sheet.dart';
import '../../../../core/l10n/l10n.dart';

/// Wraps the app: shows the consent sheet for every incoming offer, wherever
/// the user is, and opens the transfer screen once a receive starts.
class IncomingOfferListener extends ConsumerStatefulWidget {
  const IncomingOfferListener({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<IncomingOfferListener> createState() =>
      _IncomingOfferListenerState();
}

class _IncomingOfferListenerState extends ConsumerState<IncomingOfferListener> {
  StreamSubscription<IncomingOffer>? _offers;
  StreamSubscription<String>? _withdrawn;
  final Map<String, ValueNotifier<bool>> _open = {};
  final Set<String> _opened = {};

  @override
  void initState() {
    super.initState();
    final uc = sl<WatchIncomingOffers>();
    _offers = uc(const NoParams()).listen(_show);
    _withdrawn = uc.withdrawn.listen((id) => _open[id]?.value = true);
  }

  @override
  void dispose() {
    _offers?.cancel();
    _withdrawn?.cancel();
    super.dispose();
  }

  Future<void> _show(IncomingOffer offer) async {
    final nav = rootNavigatorKey.currentContext;
    if (nav == null) {
      sl<RespondToOffer>()(offer.id, accept: false);
      return;
    }
    final withdrawn = ValueNotifier(false);
    _open[offer.id] = withdrawn;
    final answer = await showModalBottomSheet<OfferAnswer>(
      context: nav,
      isScrollControlled: true,
      useRootNavigator: true,
      barrierColor: const Color(0xCC0B2A7A),
      builder: (_) => IncomingOfferSheet(offer: offer, withdrawn: withdrawn),
    );
    _open.remove(offer.id);
    if (withdrawn.value) {
      final c = rootNavigatorKey.currentContext;
      if (c != null && c.mounted) {
        ScaffoldMessenger.maybeOf(c)?.showSnackBar(
          SnackBar(content: Text(tr.peerCancelledTransfer(offer.peerName))),
        );
      }
      return;
    }
    final accept = answer?.accept ?? false;
    sl<RespondToOffer>()(offer.id, accept: accept, trust: answer?.trust ?? false);
    if (accept) _openTransfer(offer.transferId);
  }

  void _openTransfer(String id) {
    if (!_opened.add(id)) return;
    final c = rootNavigatorKey.currentContext;
    if (c != null && c.mounted) GoRouter.of(c).push(Routes.transfer(id));
  }

  @override
  Widget build(BuildContext context) {
    // Auto-accepted transfers from trusted friends open their screen too.
    ref.listen<List<TransferView>>(transfersProvider, (prev, next) {
      final before = {for (final t in prev ?? const <TransferView>[]) t.id};
      for (final t in next) {
        if (!before.contains(t.id) &&
            t.direction == TDirection.receive &&
            t.status.isActive &&
            t.groupId == null) {
          _openTransfer(t.id);
        }
      }
    });
    return widget.child;
  }
}
