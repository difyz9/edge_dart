/// Constants for the edge_dart package.

// 🚀 Updated to match Python edge-tts 7.2.3 API endpoints
const String baseUrl = 'api.msedgeservices.com/tts/cognitiveservices';
const String trustedClientToken = '6A5AA1D4EAFF4E9FB37E23D68491D6F4';

// Updated WebSocket URL to match Python implementation
const String wssUrl = 'wss://$baseUrl/websocket/v1?Ocp-Apim-Subscription-Key=$trustedClientToken';
const String voiceListUrl = 'https://$baseUrl/voices/list?Ocp-Apim-Subscription-Key=$trustedClientToken';

const String defaultVoice = 'en-US-EmmaMultilingualNeural';

// Updated to latest Chromium version matching Python edge-tts
const String chromiumFullVersion = '140.0.3485.14';
const String chromiumMajorVersion = '140';
const String secMsGecVersion = '1-$chromiumFullVersion';

const Map<String, String> baseHeaders = {
  'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36'
      ' (KHTML, like Gecko) Chrome/$chromiumMajorVersion.0.0.0 Safari/537.36'
      ' Edg/$chromiumMajorVersion.0.0.0',
  'Accept-Encoding': 'gzip, deflate, br',
  'Accept-Language': 'en-US,en;q=0.9',
};

const Map<String, String> wssHeaders = {
  'Pragma': 'no-cache',
  'Cache-Control': 'no-cache',
  'Origin': 'chrome-extension://jdiccldimpdaibmpdkjnbmckianbfold',
  'Sec-WebSocket-Protocol': 'synthesize',
  'Sec-WebSocket-Version': '13',
  ...baseHeaders,
};

const Map<String, String> voiceHeaders = {
  'Authority': 'speech.platform.bing.com',
  'Sec-CH-UA': '" Not;A Brand";v="99", "Microsoft Edge";v="$chromiumMajorVersion",'
      ' "Chromium";v="$chromiumMajorVersion"',
  'Sec-CH-UA-Mobile': '?0',
  'Accept': '*/*',
  'Sec-Fetch-Site': 'none',
  'Sec-Fetch-Mode': 'cors',
  'Sec-Fetch-Dest': 'empty',
  ...baseHeaders,
};
