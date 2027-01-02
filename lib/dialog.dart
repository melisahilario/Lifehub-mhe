import 'package:flutter/material.dart';

/// Devuelve (título, detalle) o null si se cancela.
Future<(String, String)?> askText(BuildContext context, [String? detail]) {
  var title = '', body = '';
  return showDialog<(String, String)>(
    context: context,
    builder: (c) => AlertDialog(
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(
            autofocus: true,
            decoration: const InputDecoration(labelText: 'Nombre'),
            onChanged: (v) => title = v),
        if (detail != null)
          TextField(
              maxLines: null,
              decoration: InputDecoration(labelText: detail),
              onChanged: (v) => body = v),
      ]),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(c), child: const Text('Cancelar')),
        FilledButton(
            onPressed: () {
              if (title.trim().isNotEmpty) {
                Navigator.pop(c, (title.trim(), body.trim()));
              }
            },
            child: const Text('Guardar')),
      ],
    ),
  );
}
