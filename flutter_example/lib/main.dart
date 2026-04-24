import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gift Card Store',
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final WebViewController _controller;
  bool _isWidgetExpanded = false;
  
  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0x00000000)) // Transparent background
      ..setUserAgent('Mozilla/5.0 (Linux; Android 10; SM-A102U) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/89.0.4389.72 Mobile Safari/537.36')
      ..enableZoom(false)
      ..clearCache()
      ..clearLocalStorage()
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (int progress) {
            debugPrint('Widget loading progress: $progress%');
          },
          onPageStarted: (String url) {
            debugPrint('Widget page started: $url');
          },
          onPageFinished: (String url) {
            debugPrint('Widget page finished: $url');
          },
          onWebResourceError: (WebResourceError error) {
            debugPrint('Widget error: ${error.description}');
          },
        ),
      )
      ..addJavaScriptChannel(
        'FlutterConsole',
        onMessageReceived: (JavaScriptMessage message) {
          print('🎯 Widget Console: ${message.message}');
          
          // Show success message when purchase is complete
          if (message.message == 'PURCHASE_SUCCESS') {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Purchase completed successfully!'),
                backgroundColor: Colors.green,
              ),
            );
            // Reset widget state after success
            setState(() {
              _isWidgetExpanded = false;
            });
          }

          if (message.message == 'WIDGET_ERROR') {
            setState(() {
              _isWidgetExpanded = true;
            });
          }

          if (message.message == 'WIDGET_OPENED') {
            setState(() {
              _isWidgetExpanded = true;
            });
          }
          
          // Handle when widget closes or errors occur
          if (message.message == 'WIDGET_CLOSED' || message.message.startsWith('PURCHASE_ERROR')) {
            setState(() {
              _isWidgetExpanded = false;
            });
          }

        },
      );

    _loadWidget();
  }

  String _renderHtmlWidget() {
    return '''
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Widget Only</title>
  <style>
    * {
      margin: 0;
      padding: 0;
      box-sizing: border-box;
    }
    html, body {
      height: 100%;
      background: transparent !important;
      font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;
      overflow-y: auto;
      overflow-x: hidden;
      -webkit-overflow-scrolling: touch;
    }
    body {
      padding: 0;
    }
    #buyNowWidget {
      width: 100%;
      min-height: 60px;
      position: relative;
      z-index: 1000;
    }
  </style>
</head>
<body>
  <div id="buyNowWidget"></div>

  <script>
    // Enhanced cookie handling for WebView security
    const safeCookieAccess = {
      get: function() {
        try {
          return document.cookie || '';
        } catch (e) {
          console.log('Cookie access blocked, using fallback');
          if (window.FlutterConsole) {
            FlutterConsole.postMessage('COOKIE_ACCESS_BLOCKED: ' + e.message);
          }
          return '';
        }
      },
      set: function(value) {
        try {
          document.cookie = value;
        } catch (e) {
          console.log('Cookie setting blocked:', e.message);
          if (window.FlutterConsole) {
            FlutterConsole.postMessage('COOKIE_SET_BLOCKED: ' + e.message);
          }
          if (!window._cookieStorage) {
            window._cookieStorage = {};
          }
          const parts = value.split('=');
          if (parts.length >= 2) {
            window._cookieStorage[parts[0].trim()] = parts[1].split(';')[0].trim();
          }
        }
      }
    };
    
    // Cookie override
    if (typeof Object.defineProperty === 'function') {
      try {
        Object.defineProperty(document, 'cookie', {
          get: function() {
            const realCookie = safeCookieAccess.get();
            if (realCookie) return realCookie;
            
            if (window._cookieStorage) {
              const cookies = [];
              for (const [key, value] of Object.entries(window._cookieStorage)) {
                cookies.push(`\${key}=\${value}`);
              }
              return cookies.join('; ');
            }
            return '';
          },
          set: safeCookieAccess.set,
          configurable: true
        });
        if (window.FlutterConsole) {
          FlutterConsole.postMessage('COOKIE_OVERRIDE_SUCCESS');
        }
      } catch (e) {
        if (window.FlutterConsole) {
          FlutterConsole.postMessage('COOKIE_OVERRIDE_FAILED: ' + e.message);
        }
      }
    }

    // Load widget script
    const script = document.createElement("script");
    script.src = "https://contentpp.blackhawknetwork.com/bingewidgetv2/2.0.0-dev128/widget.js";

    script.onload = function () {
      const props = {
        id: "v2",
        upc: "07675012040",
        brandName: "Dyme",
        name: "Banana Republic",
        title: "Buy a Lawson eGift",
        imgSrc: "https://images.unsplash.com/photo-1511370235399-1802cae1d32f",
        price: 25,
        minPrice: 25,
        midPrice: 100,
        maxPrice: 200,
        tenantId: "1SZBNVRHB458JSRPM1G8PADCYM",
        enableRiskStandalone: false,
        campaignId: "MGXP2SDDN64D6V94ZVAN398AKH",
        environment: "integration",
        clientConfigId: "CWSZTRHK8RGLPATKD59HMY27B8",
        contactUsEmail: "support.dyme@bhn.com",
        darkMode: false,
        primaryColor: "#e43c2f",
        agreeToFontSize: "sm",
        agreeToLabel1: "All Sales are final. By completing your order you agree to the",
        agreeToLabel2: ". The charge on your billing statement will appear as US-Lawson-GC...",
        termsAndConditionsIframeUrl: "https://example.com/",
        privacyPoliciesIframeUrl: "https://example.com/",
        onSuccess: () => {
         
        },
        onOpen: () => {
          if (window.FlutterConsole) {
            FlutterConsole.postMessage('WIDGET_OPENED');
          }
        },
        onClose: () => {
          if (window.FlutterConsole) {
            FlutterConsole.postMessage('WIDGET_CLOSED');
          }
        },
        onError: (error) => {
          if (window.FlutterConsole) {
            FlutterConsole.postMessage('WIDGET_ERROR');
          }
        },
      };

      const buyNowWidget = new BuyNowWidget(props);
      buyNowWidget.render("#buyNowWidget");
    };

    document.body.appendChild(script);
  </script>
</body>
</html>
    ''';
  }

  void _loadWidget() async {
    try {
      debugPrint('Loading widget HTML content');
      final htmlContent = _renderHtmlWidget();
      await _controller.loadHtmlString(htmlContent);
    } catch (e) {
      debugPrint('Error loading widget: $e');
    }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('You are in flutter app'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 1,
      ),
      body: Stack(
        children: [
          // Main content - hide when widget is expanded
          if (!_isWidgetExpanded)
            SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),
                  
                  // Product Info Section with Image
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Product Image inside the container
                        Container(
                          width: double.infinity,
                          height: 200,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.network(
                              'https://images.unsplash.com/photo-1511370235399-1802cae1d32f?w=400&h=200&fit=crop',
                              fit: BoxFit.cover,
                              loadingBuilder: (context, child, loadingProgress) {
                                if (loadingProgress == null) return child;
                                return Container(
                                  color: Colors.grey[300],
                                  child: Center(
                                    child: CircularProgressIndicator(
                                      value: loadingProgress.expectedTotalBytes != null
                                          ? loadingProgress.cumulativeBytesLoaded /
                                              loadingProgress.expectedTotalBytes!
                                          : null,
                                    ),
                                  ),
                                );
                              },
                              errorBuilder: (context, error, stackTrace) {
                                debugPrint('Image load error: $error');
                                return Container(
                                  color: Colors.grey[300],
                                  child: const Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.image_not_supported,
                                        size: 50,
                                        color: Colors.grey,
                                      ),
                                      SizedBox(height: 8),
                                      Text('Image failed to load'),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                        
                        const SizedBox(height: 20),
                        
                        Text(
                          'Lawson Gift Card',
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'The modern way to gift time.',
                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 16),
                        
                        // Features List
                        Column(
                          children: [
                            _buildFeatureItem('✅', 'Instant email delivery'),
                            _buildFeatureItem('✅', 'Redeemable online & in-store'),
                            _buildFeatureItem('✅', 'No expiration date'),
                          ],
                        ),
                        
                        const SizedBox(height: 16),
                        
                        // Trust Badge
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.green[50],
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.green[200]!),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.security, color: Colors.green[700], size: 20),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Secure checkout powered by Blackhawk Network',
                                  style: TextStyle(
                                    color: Colors.green[700],
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        
                        const SizedBox(height: 20),
                        
                        // WebView widget for Buy Now functionality
                        
                        Container(
                          height: 60,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: WebViewWidget(controller: _controller),
                        ),

                      ],
                    ),
                  ),
                ],
              ),
            ),
          
          // Full-screen WebView when widget is expanded
          if (_isWidgetExpanded)
            Positioned.fill(
              child: Container(
                color: Colors.white,
                child: WebViewWidget(controller: _controller),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildFeatureItem(String icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text(icon, style: const TextStyle(fontSize: 16)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[700],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
