/// 建置時可用 --dart-define=API_BASE_URL=... 覆蓋。
const apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'https://game-hall-web.sunososobro.workers.dev',
);

const categories = ['動作', '益智', '策略', '休閒', '角色扮演', '其他'];
const reportReasons = ['無法遊玩', '不當內容', '侵權', '詐騙或惡意', '其他'];
const maxReportDetail = 500;
