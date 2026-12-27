import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/app_state.dart';
import '../core/format.dart';
import '../core/icons.dart';
import '../core/theme.dart';
import '../data/models.dart';
import '../l10n/app_localizations.dart';
import '../widgets/common.dart';
import '../widgets/parts.dart';
import '../widgets/problems.dart';

/// "My work" (worker): new work near you, and the work you accepted.
/// Tapping a job opens it on the usual screens (check-in, cancel, receipt).
class MyWorkScreen extends StatefulWidget {
  const MyWorkScreen({super.key});

  @override
  State<MyWorkScreen> createState() => _MyWorkScreenState();
}

class _MyWorkScreenState extends State<MyWorkScreen> {
  List<MyJobItem>? _jobs;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final jobs = await guard(context, () => context.read<AppState>().repo.myAcceptedJobs());
    if (mounted) setState(() => _jobs = jobs ?? const []);
  }

  @override
  Widget build(BuildContext context) {
    final t = L.of(context);
    final jobs = _jobs;
    return KmScreen(
      gap: 12,
      header: KmHeader(title: t.homeMyWork, sub: t.myWorkSub, speak: t.speakMyWork),
      children: [
        BigButton(
          label: t.seeNewWork,
          icon: KmIcon.bell,
          height: 68,
          fontSize: 22,
          onTap: () async {
            await context.push('/alert');
            if (mounted) _load(); // accepted work shows in the list below
          },
        ),
        if (t.seeNewWorkSub.isNotEmpty)
          Text(t.seeNewWorkSub, textAlign: TextAlign.center, style: km(14, color: KmColors.textSecondary)),
        const SizedBox(height: 4),
        TwoLine(t.acceptedHeading, t.acceptedHeadingSub,
            style: km(22, weight: w8), subStyle: km(14, color: KmColors.textSecondary)),
        if (jobs == null)
          const Center(child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator()))
        else if (jobs.isEmpty)
          NoteBox(icon: KmIcon.briefcase, main: t.noAccepted, sub: t.noAcceptedSub,
              bg: KmColors.neutral, fg: KmColors.text)
        else
          for (final j in jobs) _JobCard(job: j, farmer: false, onTap: j.cancelledByMe ? null : () => _open(j)),
      ],
    );
  }

  Future<void> _open(MyJobItem j) async {
    final st = context.read<AppState>();
    st.repo.focusJobId = j.jobId;
    if (j.status == 'finished') {
      await context.push('/receipt');
    } else if (j.active) {
      final route = await showModalBottomSheet<String>(
        context: context,
        backgroundColor: KmColors.page,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
        builder: (_) => _WorkerJobSheet(job: j),
      );
      // Back from cancel or check-in: show what changed.
      if (route != null && mounted) await context.push(route);
    }
    if (mounted) _load();
  }
}

class _WorkerJobSheet extends StatelessWidget {
  const _WorkerJobSheet({required this.job});
  final MyJobItem job;

  @override
  Widget build(BuildContext context) {
    final t = L.of(context);
    final st = context.watch<AppState>();
    void open(String route) => Navigator.of(context).pop(route);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(st.workName(job.workTypeId, job.workTitle), style: km(26, weight: w8)),
          Text('${t.when(job.startsAt, job.startsAt.hour, job.startsAt.minute)} · ${t.money(job.rate)}',
              style: km(18, weight: w6)),
          if (job.farmerName.isNotEmpty)
            Text(personName(t, job.farmerName), style: km(16, color: KmColors.textSecondary)),
          const SizedBox(height: 16),
          BigButton(
              label: t.checkInTitle, icon: KmIcon.pin, height: 64, fontSize: 22, onTap: () => open('/check-in')),
          const SizedBox(height: 10),
          BigButton(
            label: t.callFarmer,
            icon: KmIcon.phone,
            height: 60,
            fontSize: 20,
            color: KmColors.card,
            textColor: KmColors.green,
            borderColor: KmColors.green,
            onTap: () async {
              final w = await guard(context, () => st.repo.myWork());
              if (w != null && w.farmerPhone.isNotEmpty) await callPhone(w.farmerPhone);
            },
          ),
          if (!job.checkedIn) ...[
            const SizedBox(height: 10),
            BigButton(
              label: t.cancelWork,
              height: 60,
              fontSize: 20,
              color: KmColors.card,
              textColor: KmColors.red,
              borderColor: KmColors.red,
              onTap: () => open('/cancel?side=worker'),
            ),
          ],
        ]),
      ),
    );
  }
}

/// "Work I gave" (farmer): every job asked for, with how many workers are
/// coming. Tapping a job opens who is coming, attendance or the rating.
class MyPostsScreen extends StatefulWidget {
  const MyPostsScreen({super.key});

  @override
  State<MyPostsScreen> createState() => _MyPostsScreenState();
}

class _MyPostsScreenState extends State<MyPostsScreen> {
  List<MyJobItem>? _jobs;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final jobs = await guard(context, () => context.read<AppState>().repo.myPostedJobs());
    if (mounted) setState(() => _jobs = jobs ?? const []);
  }

  @override
  Widget build(BuildContext context) {
    final t = L.of(context);
    final jobs = _jobs;
    return KmScreen(
      gap: 12,
      header: KmHeader(title: t.homeMyPosts, sub: t.myPostsSub, speak: t.speakMyPosts),
      children: [
        BigButton(
          label: t.askWorkers,
          icon: KmIcon.users,
          height: 68,
          fontSize: 22,
          color: KmColors.orange,
          onTap: () async {
            context.read<AppState>().repo.focusJobId = null;
            await context.push('/post');
            _load();
          },
        ),
        if (jobs == null)
          const Center(child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator()))
        else if (jobs.isEmpty)
          NoteBox(icon: KmIcon.users, main: t.noPosted, sub: t.noPostedSub, bg: KmColors.neutral, fg: KmColors.text)
        else
          for (final j in jobs) _JobCard(job: j, farmer: true, onTap: j.status == 'cancelled' ? null : () => _open(j)),
      ],
    );
  }

  Future<void> _open(MyJobItem j) async {
    context.read<AppState>().repo.focusJobId = j.jobId;
    final route = switch (j.status) {
      'started' => '/attendance',
      'finished' => '/review?from=farmer',
      _ => '/responses',
    };
    await context.push(route);
    _load();
  }
}

class _JobCard extends StatelessWidget {
  const _JobCard({required this.job, required this.farmer, required this.onTap});
  final MyJobItem job;
  final bool farmer;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = L.of(context);
    final st = context.watch<AppState>();
    final (status, color) = job.cancelledByMe ? (t.stCancelledByYou, KmColors.red) : switch (job.status) {
      // One colour per status: a label always has the same colour.
      'open' when farmer => (t.stOpen, KmColors.orangeText),
      'open' || 'filled' => (farmer ? t.stFilled : t.stComing, KmColors.greenText),
      'started' => (!farmer && job.checkedIn ? t.stCheckedIn : t.stStarted, KmColors.green),
      'finished' => (t.stFinished, KmColors.text),
      'expired' => (t.stMissed, KmColors.textSecondary),
      _ => (t.stCancelled, KmColors.red),
    };
    final w = st.workType(job.workTypeId);
    final village = st.villageName(job.villageId);
    return Semantics(
      button: onTap != null,
      label: '${st.workName(job.workTypeId, job.workTitle)}, $status',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: KmCard(
          padding: const EdgeInsets.all(14),
          child: Row(children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: job.active ? KmColors.greenLight : KmColors.neutral,
                borderRadius: BorderRadius.circular(16),
              ),
              alignment: Alignment.center,
              child: Ico(iconByName(w?.icon ?? 'briefcase'), size: 30,
                  color: job.active ? KmColors.green : KmColors.textSecondary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(st.workName(job.workTypeId, job.workTitle), style: km(20, weight: w8, height: 1.15)),
                Text(t.when(job.startsAt, job.startsAt.hour, job.startsAt.minute), style: km(16, weight: w6)),
                Text(
                  [
                    if (farmer && job.active) t.confirmedOf(t.digits(job.accepted), t.digits(job.workersNeeded)),
                    if (!farmer && job.farmerName.isNotEmpty) personName(t, job.farmerName),
                    if (village.isNotEmpty) village,
                    t.money(job.rate),
                  ].join(' · '),
                  style: km(15, color: KmColors.textSecondary),
                ),
                const SizedBox(height: 2),
                Text(status, style: km(16, weight: w8, color: color)),
              ]),
            ),
            if (onTap != null) const Ico(KmIcon.chevronRight, size: 26, color: KmColors.textSecondary),
          ]),
        ),
      ),
    );
  }
}
