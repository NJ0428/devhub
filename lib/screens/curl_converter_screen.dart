import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';

class CurlConverterScreen extends StatefulWidget {
  const CurlConverterScreen({super.key});

  @override
  State<CurlConverterScreen> createState() => _CurlConverterScreenState();
}

class _CurlConverterScreenState extends State<CurlConverterScreen> {
  final TextEditingController _curlController = TextEditingController();
  String _output = '';
  String _error = '';
  String _selectedLanguage = 'javascript_fetch';

  // Parsed data
  String _method = 'GET';
  String _url = '';
  Map<String, String> _headers = {};
  String _body = '';

  final List<Map<String, dynamic>> _languages = [
    {'id': 'javascript_fetch', 'name': 'JavaScript (Fetch)', 'icon': Icons.javascript},
    {'id': 'javascript_axios', 'name': 'JavaScript (Axios)', 'icon': Icons.javascript},
    {'id': 'python_requests', 'name': 'Python (Requests)', 'icon': Icons.code},
    {'id': 'python_http', 'name': 'Python (http.client)', 'icon': Icons.code},
    {'id': 'dart_http', 'name': 'Dart (http)', 'icon': Icons.flutter_dash},
    {'id': 'php_curl', 'name': 'PHP (cURL)', 'icon': Icons.php},
    {'id': 'go', 'name': 'Go', 'icon': Icons.code},
    {'id': 'java', 'name': 'Java (HttpURLConnection)', 'icon': Icons.coffee},
    {'id': 'csharp', 'name': 'C# (HttpClient)', 'icon': Icons.code},
    {'id': 'ruby', 'name': 'Ruby (Net::HTTP)', 'icon': Icons.diamond},
    {'id': 'swift', 'name': 'Swift (URLSession)', 'icon': Icons.apple},
    {'id': 'kotlin', 'name': 'Kotlin (OkHttp)', 'icon': Icons.android},
  ];

  @override
  void initState() {
    super.initState();
    _curlController.addListener(_parseCurl);
  }

  @override
  void dispose() {
    _curlController.dispose();
    super.dispose();
  }

  void _parseCurl() {
    final input = _curlController.text.trim();
    if (input.isEmpty) {
      setState(() {
        _output = '';
        _error = '';
        _method = 'GET';
        _url = '';
        _headers = {};
        _body = '';
      });
      return;
    }

    try {
      _parseAndConvert(input);
    } catch (e) {
      setState(() {
        _output = '';
        _error = '파싱 오류: $e';
      });
    }
  }

  void _parseAndConvert(String curl) {
    // Normalize the curl command
    String normalized = curl
        .replaceAll('\\\n', ' ')
        .replaceAll('\\\r\n', ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();

    // Check if it starts with curl
    if (!normalized.toLowerCase().startsWith('curl')) {
      throw Exception('curl 명령어로 시작해야 합니다');
    }

    // Remove 'curl' prefix
    normalized = normalized.substring(4).trim();

    // Parse components
    String method = 'GET';
    String url = '';
    Map<String, String> headers = {};
    String body = '';

    // Tokenize respecting quotes
    List<String> tokens = _tokenize(normalized);

    for (int i = 0; i < tokens.length; i++) {
      String token = tokens[i];

      if (token == '-X' || token == '--request') {
        if (i + 1 < tokens.length) {
          method = tokens[++i].toUpperCase();
        }
      } else if (token == '-H' || token == '--header') {
        if (i + 1 < tokens.length) {
          String header = tokens[++i];
          int colonIndex = header.indexOf(':');
          if (colonIndex > 0) {
            String key = header.substring(0, colonIndex).trim();
            String value = header.substring(colonIndex + 1).trim();
            headers[key] = value;
          }
        }
      } else if (token == '-d' || token == '--data' || token == '--data-raw' || token == '--data-binary') {
        if (i + 1 < tokens.length) {
          body = tokens[++i];
          if (method == 'GET') method = 'POST';
        }
      } else if (token == '-u' || token == '--user') {
        if (i + 1 < tokens.length) {
          String auth = tokens[++i];
          String encoded = base64Encode(utf8.encode(auth));
          headers['Authorization'] = 'Basic $encoded';
        }
      } else if (token == '-A' || token == '--user-agent') {
        if (i + 1 < tokens.length) {
          headers['User-Agent'] = tokens[++i];
        }
      } else if (token == '-e' || token == '--referer') {
        if (i + 1 < tokens.length) {
          headers['Referer'] = tokens[++i];
        }
      } else if (token == '-b' || token == '--cookie') {
        if (i + 1 < tokens.length) {
          headers['Cookie'] = tokens[++i];
        }
      } else if (!token.startsWith('-') && url.isEmpty) {
        url = token;
      }
    }

    if (url.isEmpty) {
      throw Exception('URL을 찾을 수 없습니다');
    }

    // Remove quotes from URL if present
    if ((url.startsWith("'") && url.endsWith("'")) ||
        (url.startsWith('"') && url.endsWith('"'))) {
      url = url.substring(1, url.length - 1);
    }

    setState(() {
      _method = method;
      _url = url;
      _headers = headers;
      _body = body;
      _error = '';
    });

    _generateCode();
  }

  List<String> _tokenize(String input) {
    List<String> tokens = [];
    StringBuffer current = StringBuffer();
    bool inSingleQuote = false;
    bool inDoubleQuote = false;
    bool escaped = false;

    for (int i = 0; i < input.length; i++) {
      String char = input[i];

      if (escaped) {
        current.write(char);
        escaped = false;
        continue;
      }

      if (char == '\\') {
        escaped = true;
        continue;
      }

      if (char == "'" && !inDoubleQuote) {
        inSingleQuote = !inSingleQuote;
        continue;
      }

      if (char == '"' && !inSingleQuote) {
        inDoubleQuote = !inDoubleQuote;
        continue;
      }

      if (char == ' ' && !inSingleQuote && !inDoubleQuote) {
        if (current.isNotEmpty) {
          tokens.add(current.toString());
          current.clear();
        }
        continue;
      }

      current.write(char);
    }

    if (current.isNotEmpty) {
      tokens.add(current.toString());
    }

    return tokens;
  }

  void _generateCode() {
    String code;
    switch (_selectedLanguage) {
      case 'javascript_fetch':
        code = _generateJsFetch();
        break;
      case 'javascript_axios':
        code = _generateJsAxios();
        break;
      case 'python_requests':
        code = _generatePythonRequests();
        break;
      case 'python_http':
        code = _generatePythonHttp();
        break;
      case 'dart_http':
        code = _generateDartHttp();
        break;
      case 'php_curl':
        code = _generatePhpCurl();
        break;
      case 'go':
        code = _generateGo();
        break;
      case 'java':
        code = _generateJava();
        break;
      case 'csharp':
        code = _generateCSharp();
        break;
      case 'ruby':
        code = _generateRuby();
        break;
      case 'swift':
        code = _generateSwift();
        break;
      case 'kotlin':
        code = _generateKotlin();
        break;
      default:
        code = _generateJsFetch();
    }

    setState(() => _output = code);
  }

  String _generateJsFetch() {
    final buffer = StringBuffer();
    buffer.writeln('fetch("$_url", {');
    buffer.writeln('  method: "$_method",');

    if (_headers.isNotEmpty) {
      buffer.writeln('  headers: {');
      _headers.forEach((key, value) {
        buffer.writeln('    "$key": "$value",');
      });
      buffer.writeln('  },');
    }

    if (_body.isNotEmpty) {
      final escapedBody = _body.replaceAll('"', '\\"').replaceAll('\n', '\\n');
      buffer.writeln('  body: "$escapedBody",');
    }

    buffer.writeln('})');
    buffer.writeln('.then(response => response.json())');
    buffer.writeln('.then(data => console.log(data))');
    buffer.writeln('.catch(error => console.error("Error:", error));');

    return buffer.toString();
  }

  String _generateJsAxios() {
    final buffer = StringBuffer();
    buffer.writeln('axios({');
    buffer.writeln('  method: "${_method.toLowerCase()}",');
    buffer.writeln('  url: "$_url",');

    if (_headers.isNotEmpty) {
      buffer.writeln('  headers: {');
      _headers.forEach((key, value) {
        buffer.writeln('    "$key": "$value",');
      });
      buffer.writeln('  },');
    }

    if (_body.isNotEmpty) {
      try {
        json.decode(_body);
        buffer.writeln('  data: $_body,');
      } catch (_) {
        final escapedBody = _body.replaceAll('"', '\\"');
        buffer.writeln('  data: "$escapedBody",');
      }
    }

    buffer.writeln('})');
    buffer.writeln('.then(response => console.log(response.data))');
    buffer.writeln('.catch(error => console.error(error));');

    return buffer.toString();
  }

  String _generatePythonRequests() {
    final buffer = StringBuffer();
    buffer.writeln('import requests');
    buffer.writeln();
    buffer.writeln('url = "$_url"');

    if (_headers.isNotEmpty) {
      buffer.writeln('headers = {');
      _headers.forEach((key, value) {
        buffer.writeln('    "$key": "$value",');
      });
      buffer.writeln('}');
    }

    if (_body.isNotEmpty) {
      try {
        json.decode(_body);
        buffer.writeln('data = $_body');
      } catch (_) {
        buffer.writeln('data = """$_body"""');
      }
    }

    buffer.writeln();
    buffer.write('response = requests.${_method.toLowerCase()}(url');
    if (_headers.isNotEmpty) buffer.write(', headers=headers');
    if (_body.isNotEmpty) buffer.write(', data=data');
    buffer.writeln(')');
    buffer.writeln();
    buffer.writeln('print(response.status_code)');
    buffer.writeln('print(response.json())');

    return buffer.toString();
  }

  String _generatePythonHttp() {
    final uri = Uri.parse(_url);
    final buffer = StringBuffer();
    buffer.writeln('import http.client');
    buffer.writeln('import json');
    buffer.writeln();
    buffer.writeln('conn = http.client.HTTPSConnection("${uri.host}")');
    buffer.writeln();

    if (_headers.isNotEmpty) {
      buffer.writeln('headers = {');
      _headers.forEach((key, value) {
        buffer.writeln('    "$key": "$value",');
      });
      buffer.writeln('}');
    } else {
      buffer.writeln('headers = {}');
    }

    buffer.writeln();
    final path = uri.path.isEmpty ? '/' : uri.path + (uri.query.isNotEmpty ? '?${uri.query}' : '');
    buffer.write('conn.request("$_method", "$path"');
    if (_body.isNotEmpty) {
      buffer.write(', body=\'\'\'$_body\'\'\'');
    }
    buffer.writeln(', headers=headers)');
    buffer.writeln();
    buffer.writeln('response = conn.getresponse()');
    buffer.writeln('data = response.read()');
    buffer.writeln('print(data.decode("utf-8"))');

    return buffer.toString();
  }

  String _generateDartHttp() {
    final buffer = StringBuffer();
    buffer.writeln("import 'package:http/http.dart' as http;");
    buffer.writeln();
    buffer.writeln('Future<void> makeRequest() async {');
    buffer.writeln("  final url = Uri.parse('$_url');");
    buffer.writeln();

    if (_headers.isNotEmpty) {
      buffer.writeln('  final headers = {');
      _headers.forEach((key, value) {
        buffer.writeln("    '$key': '$value',");
      });
      buffer.writeln('  };');
      buffer.writeln();
    }

    if (_body.isNotEmpty) {
      final escapedBody = _body.replaceAll("'", "\\'");
      buffer.writeln("  final body = '''$escapedBody''';");
      buffer.writeln();
    }

    buffer.write('  final response = await http.${_method.toLowerCase()}(url');
    if (_headers.isNotEmpty) buffer.write(', headers: headers');
    if (_body.isNotEmpty) buffer.write(', body: body');
    buffer.writeln(');');
    buffer.writeln();
    buffer.writeln("  print('Status: \${response.statusCode}');");
    buffer.writeln("  print('Body: \${response.body}');");
    buffer.writeln('}');

    return buffer.toString();
  }

  String _generatePhpCurl() {
    final buffer = StringBuffer();
    buffer.writeln('<?php');
    buffer.writeln();
    buffer.writeln('\$curl = curl_init();');
    buffer.writeln();
    buffer.writeln('curl_setopt_array(\$curl, [');
    buffer.writeln('    CURLOPT_URL => "$_url",');
    buffer.writeln('    CURLOPT_RETURNTRANSFER => true,');
    buffer.writeln('    CURLOPT_CUSTOMREQUEST => "$_method",');

    if (_headers.isNotEmpty) {
      buffer.writeln('    CURLOPT_HTTPHEADER => [');
      _headers.forEach((key, value) {
        buffer.writeln('        "$key: $value",');
      });
      buffer.writeln('    ],');
    }

    if (_body.isNotEmpty) {
      final escapedBody = _body.replaceAll('"', '\\"');
      buffer.writeln('    CURLOPT_POSTFIELDS => "$escapedBody",');
    }

    buffer.writeln(']);');
    buffer.writeln();
    buffer.writeln('\$response = curl_exec(\$curl);');
    buffer.writeln('\$err = curl_error(\$curl);');
    buffer.writeln();
    buffer.writeln('curl_close(\$curl);');
    buffer.writeln();
    buffer.writeln('if (\$err) {');
    buffer.writeln('    echo "cURL Error: " . \$err;');
    buffer.writeln('} else {');
    buffer.writeln('    echo \$response;');
    buffer.writeln('}');
    buffer.writeln('?>');

    return buffer.toString();
  }

  String _generateGo() {
    final buffer = StringBuffer();
    buffer.writeln('package main');
    buffer.writeln();
    buffer.writeln('import (');
    buffer.writeln('    "fmt"');
    buffer.writeln('    "io/ioutil"');
    buffer.writeln('    "net/http"');
    if (_body.isNotEmpty) buffer.writeln('    "strings"');
    buffer.writeln(')');
    buffer.writeln();
    buffer.writeln('func main() {');
    buffer.writeln('    url := "$_url"');
    buffer.writeln();

    if (_body.isNotEmpty) {
      final escapedBody = _body.replaceAll('"', '\\"').replaceAll('\n', '\\n');
      buffer.writeln('    payload := strings.NewReader("$escapedBody")');
      buffer.writeln('    req, _ := http.NewRequest("$_method", url, payload)');
    } else {
      buffer.writeln('    req, _ := http.NewRequest("$_method", url, nil)');
    }

    _headers.forEach((key, value) {
      buffer.writeln('    req.Header.Add("$key", "$value")');
    });

    buffer.writeln();
    buffer.writeln('    res, _ := http.DefaultClient.Do(req)');
    buffer.writeln('    defer res.Body.Close()');
    buffer.writeln();
    buffer.writeln('    body, _ := ioutil.ReadAll(res.Body)');
    buffer.writeln('    fmt.Println(string(body))');
    buffer.writeln('}');

    return buffer.toString();
  }

  String _generateJava() {
    final uri = Uri.parse(_url);
    final buffer = StringBuffer();
    buffer.writeln('import java.net.HttpURLConnection;');
    buffer.writeln('import java.net.URL;');
    buffer.writeln('import java.io.*;');
    buffer.writeln();
    buffer.writeln('public class HttpRequest {');
    buffer.writeln('    public static void main(String[] args) throws Exception {');
    buffer.writeln('        URL url = new URL("$_url");');
    buffer.writeln('        HttpURLConnection conn = (HttpURLConnection) url.openConnection();');
    buffer.writeln('        conn.setRequestMethod("$_method");');

    _headers.forEach((key, value) {
      buffer.writeln('        conn.setRequestProperty("$key", "$value");');
    });

    if (_body.isNotEmpty) {
      buffer.writeln('        conn.setDoOutput(true);');
      buffer.writeln('        try (OutputStream os = conn.getOutputStream()) {');
      final escapedBody = _body.replaceAll('"', '\\"');
      buffer.writeln('            byte[] input = "$escapedBody".getBytes("utf-8");');
      buffer.writeln('            os.write(input, 0, input.length);');
      buffer.writeln('        }');
    }

    buffer.writeln();
    buffer.writeln('        int responseCode = conn.getResponseCode();');
    buffer.writeln('        System.out.println("Response Code: " + responseCode);');
    buffer.writeln();
    buffer.writeln('        BufferedReader in = new BufferedReader(');
    buffer.writeln('            new InputStreamReader(conn.getInputStream()));');
    buffer.writeln('        String inputLine;');
    buffer.writeln('        StringBuilder response = new StringBuilder();');
    buffer.writeln('        while ((inputLine = in.readLine()) != null) {');
    buffer.writeln('            response.append(inputLine);');
    buffer.writeln('        }');
    buffer.writeln('        in.close();');
    buffer.writeln('        System.out.println(response.toString());');
    buffer.writeln('    }');
    buffer.writeln('}');

    return buffer.toString();
  }

  String _generateCSharp() {
    final buffer = StringBuffer();
    buffer.writeln('using System;');
    buffer.writeln('using System.Net.Http;');
    buffer.writeln('using System.Threading.Tasks;');
    buffer.writeln();
    buffer.writeln('class Program');
    buffer.writeln('{');
    buffer.writeln('    static async Task Main()');
    buffer.writeln('    {');
    buffer.writeln('        using var client = new HttpClient();');
    buffer.writeln();
    buffer.writeln('        var request = new HttpRequestMessage');
    buffer.writeln('        {');
    buffer.writeln('            Method = HttpMethod.${_method[0].toUpperCase()}${_method.substring(1).toLowerCase()},');
    buffer.writeln('            RequestUri = new Uri("$_url"),');

    if (_headers.isNotEmpty || _body.isNotEmpty) {
      if (_body.isNotEmpty) {
        final escapedBody = _body.replaceAll('"', '\\"');
        buffer.writeln('            Content = new StringContent("$escapedBody"),');
      }
    }

    buffer.writeln('        };');
    buffer.writeln();

    _headers.forEach((key, value) {
      buffer.writeln('        request.Headers.Add("$key", "$value");');
    });

    buffer.writeln();
    buffer.writeln('        var response = await client.SendAsync(request);');
    buffer.writeln('        var body = await response.Content.ReadAsStringAsync();');
    buffer.writeln('        Console.WriteLine(body);');
    buffer.writeln('    }');
    buffer.writeln('}');

    return buffer.toString();
  }

  String _generateRuby() {
    final uri = Uri.parse(_url);
    final buffer = StringBuffer();
    buffer.writeln("require 'net/http'");
    buffer.writeln("require 'uri'");
    buffer.writeln("require 'json'");
    buffer.writeln();
    buffer.writeln('uri = URI.parse("$_url")');
    buffer.writeln('http = Net::HTTP.new(uri.host, uri.port)');
    buffer.writeln('http.use_ssl = true') ;
    buffer.writeln();
    buffer.writeln('request = Net::HTTP::${_method[0].toUpperCase()}${_method.substring(1).toLowerCase()}.new(uri.request_uri)');

    _headers.forEach((key, value) {
      buffer.writeln('request["$key"] = "$value"');
    });

    if (_body.isNotEmpty) {
      buffer.writeln('request.body = \'\'\'$_body\'\'\'');
    }

    buffer.writeln();
    buffer.writeln('response = http.request(request)');
    buffer.writeln('puts response.body');

    return buffer.toString();
  }

  String _generateSwift() {
    final buffer = StringBuffer();
    buffer.writeln('import Foundation');
    buffer.writeln();
    buffer.writeln('let url = URL(string: "$_url")!');
    buffer.writeln('var request = URLRequest(url: url)');
    buffer.writeln('request.httpMethod = "$_method"');

    _headers.forEach((key, value) {
      buffer.writeln('request.setValue("$value", forHTTPHeaderField: "$key")');
    });

    if (_body.isNotEmpty) {
      final escapedBody = _body.replaceAll('"', '\\"');
      buffer.writeln('request.httpBody = "$escapedBody".data(using: .utf8)');
    }

    buffer.writeln();
    buffer.writeln('let task = URLSession.shared.dataTask(with: request) { data, response, error in');
    buffer.writeln('    if let error = error {');
    buffer.writeln('        print("Error: \\(error)")');
    buffer.writeln('        return');
    buffer.writeln('    }');
    buffer.writeln('    if let data = data, let str = String(data: data, encoding: .utf8) {');
    buffer.writeln('        print(str)');
    buffer.writeln('    }');
    buffer.writeln('}');
    buffer.writeln('task.resume()');

    return buffer.toString();
  }

  String _generateKotlin() {
    final buffer = StringBuffer();
    buffer.writeln('import okhttp3.*');
    buffer.writeln('import okhttp3.MediaType.Companion.toMediaType');
    buffer.writeln('import okhttp3.RequestBody.Companion.toRequestBody');
    buffer.writeln();
    buffer.writeln('val client = OkHttpClient()');
    buffer.writeln();

    if (_body.isNotEmpty) {
      String mediaType = _headers['Content-Type'] ?? 'application/json';
      final escapedBody = _body.replaceAll('"', '\\"');
      buffer.writeln('val mediaType = "$mediaType".toMediaType()');
      buffer.writeln('val body = "$escapedBody".toRequestBody(mediaType)');
      buffer.writeln();
    }

    buffer.writeln('val request = Request.Builder()');
    buffer.writeln('    .url("$_url")');
    buffer.write('    .${_method.toLowerCase()}(');
    if (_body.isNotEmpty) {
      buffer.write('body');
    } else if (_method != 'GET' && _method != 'HEAD') {
      buffer.write('null');
    }
    buffer.writeln(')');

    _headers.forEach((key, value) {
      buffer.writeln('    .addHeader("$key", "$value")');
    });

    buffer.writeln('    .build()');
    buffer.writeln();
    buffer.writeln('client.newCall(request).execute().use { response ->');
    buffer.writeln('    println(response.body?.string())');
    buffer.writeln('}');

    return buffer.toString();
  }

  void _copyToClipboard() {
    if (_output.isEmpty) return;
    Clipboard.setData(ClipboardData(text: _output));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('클립보드에 복사되었습니다'),
        backgroundColor: AppColors.primary,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 1),
      ),
    );
  }

  void _clear() {
    _curlController.clear();
  }

  void _loadSample() {
    _curlController.text = '''curl -X POST 'https://api.example.com/users' \\
  -H 'Content-Type: application/json' \\
  -H 'Authorization: Bearer token123' \\
  -d '{"name": "John", "email": "john@example.com"}'
''';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.terminal,
                    color: AppColors.primary,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'cURL 변환기',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        'cURL 명령어를 다양한 프로그래밍 언어로 변환합니다',
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Language Selection
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.cardBackground,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text(
                        '변환 언어',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const Spacer(),
                      TextButton.icon(
                        onPressed: _loadSample,
                        icon: const Icon(Icons.code, size: 16),
                        label: const Text('예시 불러오기'),
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _languages.map((lang) {
                      final isSelected = _selectedLanguage == lang['id'];
                      return InkWell(
                        onTap: () {
                          setState(() => _selectedLanguage = lang['id']);
                          if (_url.isNotEmpty) _generateCode();
                        },
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: isSelected ? AppColors.primary : AppColors.background,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: isSelected ? AppColors.primary : AppColors.border,
                            ),
                          ),
                          child: Text(
                            lang['name'],
                            style: TextStyle(
                              fontSize: 12,
                              color: isSelected ? Colors.white : AppColors.textPrimary,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Parsed Info
            if (_url.isNotEmpty)
              Container(
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: _getMethodColor(_method),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        _method,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _url,
                        style: const TextStyle(
                          fontSize: 13,
                          fontFamily: 'monospace',
                          color: AppColors.textPrimary,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (_headers.isNotEmpty)
                      Container(
                        margin: const EdgeInsets.only(left: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.cardBackground,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          '${_headers.length} headers',
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    if (_body.isNotEmpty)
                      Container(
                        margin: const EdgeInsets.only(left: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.cardBackground,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text(
                          'body',
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                  ],
                ),
              ),

            // Input/Output
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth >= 800;

                  if (isWide) {
                    return Row(
                      children: [
                        Expanded(child: _buildInputPanel()),
                        const SizedBox(width: 16),
                        Expanded(child: _buildOutputPanel()),
                      ],
                    );
                  } else {
                    return Column(
                      children: [
                        Expanded(child: _buildInputPanel()),
                        const SizedBox(height: 16),
                        Expanded(child: _buildOutputPanel()),
                      ],
                    );
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getMethodColor(String method) {
    switch (method) {
      case 'GET':
        return Colors.green;
      case 'POST':
        return Colors.blue;
      case 'PUT':
        return Colors.orange;
      case 'PATCH':
        return Colors.purple;
      case 'DELETE':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Widget _buildInputPanel() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.grey.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text(
                    'cURL',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                const Text(
                  '입력',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: _clear,
                  icon: const Icon(Icons.clear, size: 16),
                  label: const Text('지우기'),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.border),
          Expanded(
            child: TextField(
              controller: _curlController,
              maxLines: null,
              expands: true,
              textAlignVertical: TextAlignVertical.top,
              style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 13,
                color: AppColors.textPrimary,
              ),
              decoration: const InputDecoration(
                hintText: 'curl 명령어를 붙여넣으세요...\n\n예시:\ncurl -X GET "https://api.example.com/data" \\\n  -H "Authorization: Bearer token"',
                hintStyle: TextStyle(color: AppColors.textSecondary),
                border: InputBorder.none,
                contentPadding: EdgeInsets.all(16),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOutputPanel() {
    final langName = _languages.firstWhere((l) => l['id'] == _selectedLanguage)['name'];
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _error.isNotEmpty ? Colors.red.shade400 : AppColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _error.isNotEmpty
                        ? Colors.red.withValues(alpha: 0.1)
                        : AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    langName,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: _error.isNotEmpty ? Colors.red : AppColors.primary,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                const Text(
                  '결과',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const Spacer(),
                if (_output.isNotEmpty)
                  TextButton.icon(
                    onPressed: _copyToClipboard,
                    icon: const Icon(Icons.copy, size: 16),
                    label: const Text('복사'),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.primary,
                    ),
                  ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.border),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: SelectableText(
                _error.isNotEmpty
                    ? _error
                    : (_output.isEmpty ? '변환된 코드가 여기에 표시됩니다' : _output),
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 13,
                  color: _error.isNotEmpty
                      ? Colors.red
                      : (_output.isEmpty ? AppColors.textSecondary : AppColors.textPrimary),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
