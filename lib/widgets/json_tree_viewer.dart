import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../theme/app_theme.dart';

class JsonTreeViewer extends StatelessWidget {
  final dynamic data;
  final String? rootKey;

  const JsonTreeViewer({
    super.key,
    required this.data,
    this.rootKey,
  });

  @override
  Widget build(BuildContext context) {
    return _buildNode(data, rootKey, 0);
  }

  Widget _buildNode(dynamic value, String? key, int depth) {
    if (value is Map) {
      return _JsonMapNode(
        nodeKey: key,
        map: value,
        depth: depth,
      );
    } else if (value is List) {
      return _JsonListNode(
        nodeKey: key,
        list: value,
        depth: depth,
      );
    } else {
      return _JsonValueNode(
        nodeKey: key,
        value: value,
        depth: depth,
      );
    }
  }
}

class _JsonMapNode extends StatefulWidget {
  final String? nodeKey;
  final Map map;
  final int depth;

  const _JsonMapNode({
    this.nodeKey,
    required this.map,
    required this.depth,
  });

  @override
  State<_JsonMapNode> createState() => _JsonMapNodeState();
}

class _JsonMapNodeState extends State<_JsonMapNode> {
  bool _isExpanded = true;

  @override
  Widget build(BuildContext context) {
    final entries = widget.map.entries.toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: () => setState(() => _isExpanded = !_isExpanded),
          borderRadius: BorderRadius.circular(4),
          child: Padding(
            padding: EdgeInsets.only(left: widget.depth * 16.0),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                FaIcon(
                  _isExpanded
                      ? FontAwesomeIcons.caretDown
                      : FontAwesomeIcons.caretRight,
                  size: 10,
                  color: AppColors.textMuted,
                ),
                const SizedBox(width: 6),
                if (widget.nodeKey != null) ...[
                  Text(
                    '"${widget.nodeKey}"',
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontFamily: 'monospace',
                      fontSize: 13,
                    ),
                  ),
                  const Text(
                    ': ',
                    style: TextStyle(
                      color: AppColors.textMuted,
                      fontFamily: 'monospace',
                      fontSize: 13,
                    ),
                  ),
                ],
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.warning.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    '{ } 객체',
                    style: TextStyle(
                      color: AppColors.warning,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  '${entries.length}개',
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (_isExpanded)
          ...entries.map((entry) {
            return Padding(
              padding: const EdgeInsets.only(top: 4),
              child: _buildChild(entry.key.toString(), entry.value, widget.depth + 1),
            );
          }),
      ],
    );
  }

  Widget _buildChild(String key, dynamic value, int depth) {
    if (value is Map) {
      return _JsonMapNode(nodeKey: key, map: value, depth: depth);
    } else if (value is List) {
      return _JsonListNode(nodeKey: key, list: value, depth: depth);
    } else {
      return _JsonValueNode(nodeKey: key, value: value, depth: depth);
    }
  }
}

class _JsonListNode extends StatefulWidget {
  final String? nodeKey;
  final List list;
  final int depth;

  const _JsonListNode({
    this.nodeKey,
    required this.list,
    required this.depth,
  });

  @override
  State<_JsonListNode> createState() => _JsonListNodeState();
}

class _JsonListNodeState extends State<_JsonListNode> {
  bool _isExpanded = true;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: () => setState(() => _isExpanded = !_isExpanded),
          borderRadius: BorderRadius.circular(4),
          child: Padding(
            padding: EdgeInsets.only(left: widget.depth * 16.0),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                FaIcon(
                  _isExpanded
                      ? FontAwesomeIcons.caretDown
                      : FontAwesomeIcons.caretRight,
                  size: 10,
                  color: AppColors.textMuted,
                ),
                const SizedBox(width: 6),
                if (widget.nodeKey != null) ...[
                  Text(
                    '"${widget.nodeKey}"',
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontFamily: 'monospace',
                      fontSize: 13,
                    ),
                  ),
                  const Text(
                    ': ',
                    style: TextStyle(
                      color: AppColors.textMuted,
                      fontFamily: 'monospace',
                      fontSize: 13,
                    ),
                  ),
                ],
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.info.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    '[ ] 배열',
                    style: TextStyle(
                      color: AppColors.info,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  '${widget.list.length}개',
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (_isExpanded)
          ...widget.list.asMap().entries.map((entry) {
            return Padding(
              padding: const EdgeInsets.only(top: 4),
              child: _buildChild('[${entry.key}]', entry.value, widget.depth + 1),
            );
          }),
      ],
    );
  }

  Widget _buildChild(String key, dynamic value, int depth) {
    if (value is Map) {
      return _JsonMapNode(nodeKey: key, map: value, depth: depth);
    } else if (value is List) {
      return _JsonListNode(nodeKey: key, list: value, depth: depth);
    } else {
      return _JsonValueNode(nodeKey: key, value: value, depth: depth);
    }
  }
}

class _JsonValueNode extends StatelessWidget {
  final String? nodeKey;
  final dynamic value;
  final int depth;

  const _JsonValueNode({
    this.nodeKey,
    required this.value,
    required this.depth,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(left: depth * 16.0 + 16),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (nodeKey != null) ...[
            Text(
              nodeKey!.startsWith('[') ? nodeKey! : '"$nodeKey"',
              style: const TextStyle(
                color: AppColors.primary,
                fontFamily: 'monospace',
                fontSize: 13,
              ),
            ),
            const Text(
              ': ',
              style: TextStyle(
                color: AppColors.textMuted,
                fontFamily: 'monospace',
                fontSize: 13,
              ),
            ),
          ],
          _buildValue(),
        ],
      ),
    );
  }

  Widget _buildValue() {
    if (value == null) {
      return const Text(
        'null',
        style: TextStyle(
          color: AppColors.secondary,
          fontFamily: 'monospace',
          fontSize: 13,
          fontStyle: FontStyle.italic,
        ),
      );
    } else if (value is bool) {
      return Text(
        value.toString(),
        style: const TextStyle(
          color: AppColors.warning,
          fontFamily: 'monospace',
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      );
    } else if (value is num) {
      return Text(
        value.toString(),
        style: const TextStyle(
          color: AppColors.success,
          fontFamily: 'monospace',
          fontSize: 13,
        ),
      );
    } else {
      return Text(
        '"$value"',
        style: const TextStyle(
          color: AppColors.danger,
          fontFamily: 'monospace',
          fontSize: 13,
        ),
      );
    }
  }
}
