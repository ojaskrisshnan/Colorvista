import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../models/models.dart';
import '../themes/theme.dart';

class AiDesignerScreen extends StatefulWidget {
  const AiDesignerScreen({super.key});

  @override
  State<AiDesignerScreen> createState() => _AiDesignerScreenState();
}

class _AiDesignerScreenState extends State<AiDesignerScreen> {
  final _inputController = TextEditingController();
  final List<ChatMessage> _messages = [];
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    // Welcome message
    _messages.add(ChatMessage(
      text: "Hello! I am your AI Interior Designer. Describe what mood or theme you want for your room, and I will recommend perfect paint palettes, wallpapers, and decor!",
      isUser: false,
    ));
  }

  Future<void> _sendMessage() async {
    final query = _inputController.text.trim();
    if (query.isEmpty) return;

    setState(() {
      _messages.add(ChatMessage(text: query, isUser: true));
      _inputController.clear();
      _loading = true;
    });

    try {
      final response = await http.post(
        Uri.parse('http://localhost:5050/api/ai/suggest'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'prompt': query}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final recommendations = RecommendationResult.fromJson(data);
        
        setState(() {
          _messages.add(ChatMessage(
            text: "Based on your prompt, here is a curated design plan:",
            isUser: false,
            recommendation: recommendations,
          ));
        });
      } else {
        setState(() {
          _messages.add(ChatMessage(text: "Sorry, I encountered an issue processing your recommendations.", isUser: false));
        });
      }
    } catch (e) {
      setState(() {
        _messages.add(ChatMessage(text: "Network error: Make sure the server is running on port 5050.", isUser: false));
      });
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('AI Interior Designer')),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, idx) {
                final msg = _messages[idx];
                return _buildMessageBubble(msg);
              },
            ),
          ),
          if (_loading)
            const Padding(
              padding: EdgeInsets.all(8.0),
              child: CircularProgressIndicator(),
            ),
          _buildInputBar(),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessage msg) {
    return Align(
      alignment: msg.isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: msg.isUser ? AppTheme.primaryGlow.withOpacity(0.15) : Colors.white.withOpacity(0.06),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(20),
            topRight: const Radius.circular(20),
            bottomLeft: Radius.circular(msg.isUser ? 20 : 0),
            bottomRight: Radius.circular(msg.isUser ? 0 : 20),
          ),
          border: Border.all(
            color: msg.isUser ? AppTheme.primaryGlow.withOpacity(0.3) : Colors.white.withOpacity(0.1),
            width: 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(msg.text, style: const TextStyle(color: Colors.white, fontSize: 14)),
            if (msg.recommendation != null) ...[
              const SizedBox(height: 12),
              _buildRecommendationCard(msg.recommendation!),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildRecommendationCard(RecommendationResult rec) {
    final appState = Provider.of<AppState>(context, listen: false);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(color: Colors.white24),
        const Text('RECOMMENDED SHADES:', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryGlow, fontSize: 12)),
        const SizedBox(height: 8),
        _buildShadeRow('Primary Wall', rec.primaryVal, () {
          final shade = PaintShade(id: 999, company: rec.primaryBrand, name: rec.primaryName, shadeCode: rec.primaryCode, rgb: '0,0,0', hex: rec.primaryHex, lrv: 50, finishType: 'Matte', usage: 'Interior', texture: 'Smooth');
          appState.selectPaint(shade);
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Primary Paint Selected: ${rec.primaryName}')));
        }),
        _buildShadeRow('Accent Wall', rec.accentVal, () {
          final shade = PaintShade(id: 998, company: rec.accentBrand, name: rec.accentName, shadeCode: rec.accentCode, rgb: '0,0,0', hex: rec.accentHex, lrv: 50, finishType: 'Matte', usage: 'Interior', texture: 'Smooth');
          appState.selectPaint(shade);
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Accent Paint Selected: ${rec.accentName}')));
        }),
        _buildShadeRow('Ceiling Color', rec.ceilingVal, () {
          final shade = PaintShade(id: 997, company: rec.ceilingBrand, name: rec.ceilingName, shadeCode: rec.ceilingCode, rgb: '0,0,0', hex: rec.ceilingHex, lrv: 50, finishType: 'Matte', usage: 'Interior', texture: 'Smooth');
          appState.selectPaint(shade);
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Ceiling Paint Selected: ${rec.ceilingName}')));
        }),
        const Divider(color: Colors.white24),
        _buildDetailText('Wallpaper Texture', rec.wallpaper),
        _buildDetailText('Recommended Furniture', rec.furniture),
        _buildDetailText('Decor Inspiration', rec.decor),
      ],
    );
  }

  Widget _buildShadeRow(String label, String value, VoidCallback onSelect) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('$label: $value', style: const TextStyle(color: Colors.white70, fontSize: 12)),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
              minimumSize: const Size(40, 24),
            ),
            onPressed: onSelect,
            child: const Text('Apply', style: TextStyle(fontSize: 10)),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailText(String label, String val) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: RichText(
        text: TextSpan(
          style: const TextStyle(color: Colors.white70, fontSize: 12),
          children: [
            TextSpan(text: '$label: ', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
            TextSpan(text: val),
          ],
        ),
      ),
    );
  }

  Widget _buildInputBar() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _inputController,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'Ask AI interior design ideas...',
                  hintStyle: const TextStyle(color: Colors.white38),
                  filled: true,
                  fillColor: Colors.white.withOpacity(0.05),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none),
                ),
                onSubmitted: (v) => _sendMessage(),
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              icon: const Icon(Icons.send, color: AppTheme.primaryGlow),
              onPressed: _sendMessage,
            ),
          ],
        ),
      ),
    );
  }
}

class ChatMessage {
  final String text;
  final bool isUser;
  final RecommendationResult? recommendation;

  ChatMessage({required this.text, required this.isUser, this.recommendation});
}

class RecommendationResult {
  final String primaryVal;
  final String primaryHex;
  final String primaryBrand;
  final String primaryName;
  final String primaryCode;

  final String accentVal;
  final String accentHex;
  final String accentBrand;
  final String accentName;
  final String accentCode;

  final String ceilingVal;
  final String ceilingHex;
  final String ceilingBrand;
  final String ceilingName;
  final String ceilingCode;

  final String wallpaper;
  final String furniture;
  final String decor;

  RecommendationResult({
    required this.primaryVal,
    required this.primaryHex,
    required this.primaryBrand,
    required this.primaryName,
    required this.primaryCode,
    required this.accentVal,
    required this.accentHex,
    required this.accentBrand,
    required this.accentName,
    required this.accentCode,
    required this.ceilingVal,
    required this.ceilingHex,
    required this.ceilingBrand,
    required this.ceilingName,
    required this.ceilingCode,
    required this.wallpaper,
    required this.furniture,
    required this.decor,
  });

  factory RecommendationResult.fromJson(Map<String, dynamic> json) {
    final p = json['primary'] ?? {};
    final a = json['accent'] ?? {};
    final c = json['ceiling'] ?? {};

    return RecommendationResult(
      primaryVal: "${p['name']} (${p['brand']})",
      primaryHex: p['hex'] ?? '#FFFFFF',
      primaryBrand: p['brand'] ?? '',
      primaryName: p['name'] ?? '',
      primaryCode: p['shade'] ?? '',

      accentVal: "${a['name']} (${a['brand']})",
      accentHex: a['hex'] ?? '#FFFFFF',
      accentBrand: a['brand'] ?? '',
      accentName: a['name'] ?? '',
      accentCode: a['shade'] ?? '',

      ceilingVal: "${c['name']} (${c['brand']})",
      ceilingHex: c['hex'] ?? '#FFFFFF',
      ceilingBrand: c['brand'] ?? '',
      ceilingName: c['name'] ?? '',
      ceilingCode: c['shade'] ?? '',

      wallpaper: json['wallpaper'] ?? '',
      furniture: json['furniture'] ?? '',
      decor: json['decor'] ?? '',
    );
  }
}
