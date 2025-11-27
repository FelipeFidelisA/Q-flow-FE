import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import '../services/api_service.dart';
// Só será usado em build Web. Em outras plataformas, esse import não deve ser utilizado.
// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;
import 'dart:ui_web' as ui_web; // acesso a platformViewRegistry no Web

class TvDashboardScreen extends StatefulWidget {
  final int tenantId;
  const TvDashboardScreen({super.key, required this.tenantId});

  @override
  State<TvDashboardScreen> createState() => _TvDashboardScreenState();
}

class _TvDashboardScreenState extends State<TvDashboardScreen> {
  html.IFrameElement? _iframe;
  String _viewId = '';

  @override
  void initState() {
    super.initState();
    if (kIsWeb) {
      _viewId = 'tv-dashboard-iframe-${widget.tenantId}';
      final src = '${ApiService.baseUrl}/tv-panel/dashboard/tv?tenantId=${widget.tenantId}';
      _iframe = html.IFrameElement()
        ..src = src
        ..style.border = 'none'
        ..style.width = '100%'
        ..style.height = '100%';
          // Registro do iframe para uso em HtmlElementView
          ui_web.platformViewRegistry.registerViewFactory(_viewId, (int id) => _iframe!);
    }
  }

  void _reload() {
    if (!kIsWeb || _iframe == null) return;
    final bust = DateTime.now().millisecondsSinceEpoch;
    final base = '${ApiService.baseUrl}/tv-panel/dashboard/tv?tenantId=${widget.tenantId}';
    _iframe!.src = '$base&_ts=$bust';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5FCFF),
      appBar: AppBar(
        title: const Text('Painel TV - Q-Flow'),
        backgroundColor: const Color(0xFF87CEEB),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _reload,
            tooltip: 'Recarregar painel',
          ),
        ],
      ),
      body: kIsWeb
          ? Container(
              width: double.infinity,
              height: double.infinity,
              color: const Color(0xFFF5FCFF),
              child: _iframe == null
                  ? const Center(child: Text('Carregando painel...'))
                  : HtmlElementView(viewType: _viewId),
            )
          : const Center(
              child: Padding(
                padding: EdgeInsets.all(24.0),
                child: Text(
                  'Painel TV disponível apenas na versão Web.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 18),
                ),
              ),
            ),
    );
  }
}
