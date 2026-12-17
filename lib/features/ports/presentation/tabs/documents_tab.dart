import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../app/app_services.dart';
import '../../../../core/format/dates.dart';
import '../../../../core/icons/app_icon.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/api_action.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_icon_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../core/widgets/display.dart';
import '../../../../core/widgets/pressable.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../core/widgets/toast.dart';
import '../../../../l10n/l10n.dart';
import '../../../messages/presentation/chat_image.dart';
import '../../data/document_download.dart';
import '../../data/port_models.dart';
import '../../data/ports_api.dart';
import '../widgets/port_layout.dart';

const documentExtensions = ['doc', 'docx', 'odt', 'rtf', 'txt', 'xls', 'xlsx', 'ods', 'csv', 'pdf', 'jpg', 'jpeg', 'png', 'webp', 'gif'];

class DocumentsTab extends StatefulWidget {
  const DocumentsTab({super.key, required this.port, required this.api});

  final Port port;
  final PortsApi api;

  @override
  State<DocumentsTab> createState() => _DocumentsTabState();
}

class _DocumentsTabState extends State<DocumentsTab> {
  final _query = TextEditingController();
  List<PortDocument> _documents = const [];
  Object? _error;
  bool _loading = true;
  int _uploading = 0;

  Port get _port => widget.port;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final docs = await widget.api.documents(_port.id);
      if (!mounted) return;
      setState(() {
        _documents = docs;
        _error = null;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e;
        _loading = false;
      });
    }
  }

  List<PortDocument> get _filtered {
    final q = _query.text.trim().toLowerCase().replaceFirst(RegExp(r'^#'), '');
    if (q.isEmpty) return _documents;
    return _documents.where((d) => d.name.toLowerCase().contains(q) || d.key.toLowerCase() == q).toList();
  }

  bool _canDelete(PortDocument doc, int? me) => _port.isClosed ? _port.isOwner : _port.canManage || (doc.user != null && doc.user!.id == me);

  Future<void> _pick() async {
    final l10n = context.l10n;
    final files = await openFiles(
      acceptedTypeGroups: [XTypeGroup(label: l10n.portTabDocuments, extensions: documentExtensions)],
    );
    if (files.isEmpty || !mounted) return;
    setState(() => _uploading += files.length);
    for (final file in files) {
      if (!mounted) return;
      PortDocument? doc;
      await runAction(context, () async => doc = await widget.api.upload(_port.id, file.path));
      if (!mounted) return;
      setState(() {
        _uploading -= 1;
        if (doc != null) _documents = [doc!, ..._documents];
      });
      if (doc != null) showToast(context, l10n.portUploaded(file.name, '#${doc!.key}'), tone: ToastTone.success);
    }
  }

  Future<void> _open(PortDocument doc) async {
    if (doc.kind == 'image') {
      await showImageViewer(context, '${doc.url}?inline=1', doc.name);
      return;
    }
    await _download(doc);
  }

  Future<void> _download(PortDocument doc) async {
    final l10n = context.l10n;
    final api = AppServicesScope.of(context).api;
    final inline = doc.kind == 'pdf';
    try {
      final path = await downloadDocument(api: api, url: inline ? '${doc.url}?inline=1' : doc.url, name: doc.name);
      if (!await launchUrl(Uri.file(path))) throw StateError('launch');
    } catch (_) {
      if (mounted) showToast(context, l10n.portDocOpenFailed, tone: ToastTone.error);
    }
  }

  Future<void> _copyKey(PortDocument doc) async {
    await Clipboard.setData(ClipboardData(text: '#${doc.key}'));
    if (mounted) showToast(context, context.l10n.portKeyCopied('#${doc.key}'), tone: ToastTone.success);
  }

  Future<void> _delete(PortDocument doc) async {
    final l10n = context.l10n;
    final ok = await showConfirm(
      context,
      title: l10n.commonDeleteName(doc.name),
      message: l10n.portDocDeleteMessage,
      confirmText: l10n.delete,
      cancelText: l10n.cancel,
      danger: true,
    );
    if (!ok || !mounted) return;
    final done = await runAction(context, () => widget.api.deleteDocument(doc.id), success: l10n.portDocDeleted(doc.name));
    if (done && mounted) setState(() => _documents = _documents.where((d) => d.id != doc.id).toList());
  }

  AppIcons _icon(String kind) => switch (kind) {
    'sheet' => AppIcons.fileSheet,
    'pdf' => AppIcons.file,
    'image' => AppIcons.image,
    _ => AppIcons.fileText,
  };

  String _kind(AppLocalizations l10n, String kind) => switch (kind) {
    'sheet' => l10n.portDocKindSheet,
    'pdf' => l10n.portDocKindPdf,
    'image' => l10n.commonImage,
    _ => l10n.commonDocument,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    if (_loading) return Center(child: CircularProgressIndicator(strokeWidth: 2.4, color: c.accent));
    if (_error != null && _documents.isEmpty) {
      return Center(
        child: ErrorState(error: _error, onRetry: _load),
      );
    }
    final me = AppServicesScope.of(context).auth.account?.id;
    final shown = _filtered;
    return PortScroll(
      onRefresh: _load,
      children: [
        Row(
          children: [
            Expanded(
              child: AppTextField(controller: _query, icon: AppIcons.search, hint: l10n.portDocSearch, onChanged: (_) => setState(() {})),
            ),
            if (!_port.isClosed) ...[
              const SizedBox(width: 10),
              AppButton.primary(
                label: _uploading > 0 ? l10n.portUploading(_uploading) : l10n.commonUpload,
                icon: AppIcons.upload,
                onPressed: _uploading > 0 ? null : _pick,
              ),
            ],
          ],
        ),
        Text(l10n.portDocCount(_documents.length), style: AppText.caption.copyWith(color: c.textMuted)),
        if (shown.isEmpty)
          _documents.isEmpty
              ? EmptyState(icon: AppIcons.folder, title: l10n.portDocEmptyTitle, hint: _port.isClosed ? l10n.portDocEmptyClosed : l10n.portDocEmptyHint)
              : EmptyState(icon: AppIcons.search, title: l10n.portDocNoMatch(_query.text.trim()))
        else
          PortCard(
            child: Divided(
              children: [
                for (final d in shown)
                  Row(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(color: c.surface2, borderRadius: AppRadius.all(AppRadius.md)),
                        alignment: Alignment.center,
                        child: AppIcon(_icon(d.kind), size: 18, color: c.textMuted),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Pressable(
                          onTap: () => _open(d),
                          semanticLabel: d.name,
                          builder: (context, state) => ConstrainedBox(
                            constraints: const BoxConstraints(minHeight: 44),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  d.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppText.body.copyWith(fontWeight: FontWeight.w600, color: state.active ? c.accent : c.text),
                                ),
                                Text(
                                  [
                                    _kind(l10n, d.kind),
                                    fileSizeText(d.size),
                                    if (d.user != null) '@${d.user!.username}',
                                    context.timeAgo(d.createdAt),
                                  ].join(' · '),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppText.small.copyWith(color: c.textDim),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Pressable(
                        onTap: () => _copyKey(d),
                        tooltip: l10n.portCopyKey('#${d.key}'),
                        semanticLabel: l10n.portCopyKey('#${d.key}'),
                        builder: (context, state) => ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
                          child: Center(child: KeyHint('#${d.key}')),
                        ),
                      ),
                      AppIconButton(icon: AppIcons.download, label: l10n.portDownload(d.name), onPressed: () => _download(d)),
                      if (_canDelete(d, me))
                        AppIconButton(
                          icon: AppIcons.trash,
                          label: l10n.commonDeleteName(d.name),
                          variant: AppIconButtonVariant.danger,
                          onPressed: () => _delete(d),
                        ),
                    ],
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
