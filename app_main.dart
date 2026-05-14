import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(HariBeatApp());
}

class HariBeatApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'HARIBEAT',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: Color(0xFF666363),
        textTheme: ThemeData.dark().textTheme,
      ),
      home: AppRoot(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class AppRoot extends StatefulWidget {
  @override
  _AppRootState createState() => _AppRootState();
}

class _AppRootState extends State<AppRoot> {
  int _index = 0;
  @override
  Widget build(BuildContext context) {
    final pages = [DevicePage(), PlaylistPage(), ConsolePage()];
    return Scaffold(
      body: pages[_index],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        backgroundColor: Color(0xFF010101),
        selectedItemColor: Color(0xFF2B756C),
        unselectedItemColor: Colors.white70,
        items: [
          BottomNavigationBarItem(icon: Icon(Icons.speaker), label: '连接音响'),
          BottomNavigationBarItem(icon: Icon(Icons.queue_music), label: '歌单'),
          BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'MC 控台'),
        ],
      ),
    );
  }
}

// ---------- Device Page ----------
class DevicePage extends StatefulWidget {
  @override
  _DevicePageState createState() => _DevicePageState();
}

enum DeviceState { searching, found, connected, failed, none }

class _DevicePageState extends State<DevicePage> {
  DeviceState status = DeviceState.searching;
  List<Map<String, dynamic>> devices = [];
  String? connectedId;

  @override
  void initState() {
    super.initState();
    _loadState();
    _startScan();
  }

  Future<void> _loadState() async {
    final p = await SharedPreferences.getInstance();
    setState(() {
      connectedId = p.getString('connected_device');
      if (connectedId != null) status = DeviceState.connected;
    });
  }

  Future<void> _startScan() async {
    setState(() {
      status = DeviceState.searching;
      devices = [];
    });
    await Future.delayed(Duration(seconds: 2));
    // Simulated devices
    devices = [
      {'id': 'd1', 'name': '舞台音响 A', 'rssi': -40},
      {'id': 'd2', 'name': '蓝牙音箱 B', 'rssi': -60},
      {'id': 'd3', 'name': '便携音响 C', 'rssi': -80},
    ];
    devices.sort((a, b) => a['rssi'].compareTo(b['rssi']));
    setState(() {
      status = devices.isNotEmpty ? DeviceState.found : DeviceState.none;
    });
  }

  Future<void> _connect(String id) async {
    setState(() => status = DeviceState.searching);
    await Future.delayed(Duration(seconds: 1));
    final ok = (id != 'd3'); // simulate failure for d3
    if (ok) {
      final p = await SharedPreferences.getInstance();
      await p.setString('connected_device', id);
      setState(() {
        connectedId = id;
        status = DeviceState.connected;
      });
      HapticFeedback.lightImpact();
    } else {
      setState(() => status = DeviceState.failed);
      HapticFeedback.vibrate();
      _showToast('设备配对失败，建议靠近设备后重试');
    }
  }

  Future<void> _disconnect() async {
    final p = await SharedPreferences.getInstance();
    await p.remove('connected_device');
    setState(() {
      connectedId = null;
      status = DeviceState.none;
    });
    _showToast('音响已断开');
  }

  void _showToast(String s) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s)));
  }

  @override
  Widget build(BuildContext context) {
    String statusText = '';
    Widget statusIcon = SizedBox.shrink();
    switch (status) {
      case DeviceState.none:
        statusText = '未找到设备，请检查音响是否开机、蓝牙是否开启';
        statusIcon = Icon(Icons.search_off, color: Colors.grey);
        break;
      case DeviceState.searching:
        statusText = '扫描中，请稍候';
        statusIcon = SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white));
        break;
      case DeviceState.found:
        statusText = '已找到可用设备，请点击连接';
        statusIcon = Icon(Icons.wifi_tethering, color: Color(0xFF34C759));
        break;
      case DeviceState.connected:
        statusText = '设备已连接，可正常控音';
        statusIcon = Icon(Icons.check_circle, color: Color(0xFF34C759));
        break;
      case DeviceState.failed:
        statusText = '连接失败，请重试或切换设备';
        statusIcon = Icon(Icons.error, color: Color(0xFFFF3B30));
        break;
    }

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('现场音响连接', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                    SizedBox(height: 6),
                    Text('自动搜索周边蓝牙音响 / 外放设备', style: TextStyle(color: Colors.white70)),
                  ],
                ),
                IconButton(
                    icon: Icon(Icons.refresh),
                    onPressed: () async {
                      await _startScan();
                    })
              ],
            ),
            SizedBox(height: 12),
            Card(
              color: Color(0xFF010101),
              child: ListTile(
                leading: statusIcon,
                title: Text(statusText, style: TextStyle(fontSize: 14)),
                trailing: connectedId != null
                    ? TextButton(
                        child: Text('断开连接', style: TextStyle(color: Colors.white)),
                        onPressed: _disconnect,
                      )
                    : null,
              ),
            ),
            SizedBox(height: 12),
            Expanded(
              child: ListView.builder(
                itemCount: devices.length,
                itemBuilder: (c, i) {
                  final d = devices[i];
                  final id = d['id'];
                  final connected = connectedId == id;
                  return Card(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    color: connected ? Color(0xFF2B756C) : Color(0xFF888888),
                    child: ListTile(
                      title: Text(d['name'], style: TextStyle(fontWeight: FontWeight.bold)),
                      leading: Icon(Icons.signal_wifi_4_bar),
                      trailing: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          primary: connected ? Colors.green : Colors.white,
                          onPrimary: connected ? Colors.white : Colors.black,
                        ),
                        child: Text(connected ? '已连接' : '点击连接'),
                        onPressed: connected ? null : () => _connect(id),
                      ),
                    ),
                  );
                },
              ),
            ),
            SizedBox(height: 8),
            Text('提示：后台保持连接，切换页面不会断连', style: TextStyle(color: Colors.white70)),
          ],
        ),
      ),
    );
  }
}

// ---------- Playlist Page ----------
class PlaylistPage extends StatefulWidget {
  @override
  _PlaylistPageState createState() => _PlaylistPageState();
}

class _PlaylistPageState extends State<PlaylistPage> {
  List<Map<String, String>> playlists = [
    {'id': 'test', 'title': '活动开场试音', 'desc': '设备测试专用，节奏平缓'},
    {'id': 'bang', 'title': '炸场高能歌单', 'desc': '瞬间拉高现场氛围'},
    {'id': 'steady', 'title': '平稳控场歌单', 'desc': '主持人讲话、流程过渡用'},
    {'id': 'practice', 'title': '街舞练舞歌单', 'desc': 'Cypher、基本功练习用'},
    {'id': 'soft', 'title': '轻柔背景歌单', 'desc': '签到、入座、闲聊垫底'},
  ];
  String? selectedId;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    setState(() => selectedId = p.getString('selected_playlist'));
  }

  Future<void> _select(String id) async {
    final p = await SharedPreferences.getInstance();
    await p.setString('selected_playlist', id);
    setState(() => selectedId = id);
    HapticFeedback.mediumImpact();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('已选择歌单')));
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('现场氛围歌单', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          SizedBox(height: 6),
          Text('一键选择适配当下活动的背景音乐', style: TextStyle(color: Colors.white70)),
          SizedBox(height: 12),
          Expanded(
            child: GridView.count(
              crossAxisCount: 1,
              childAspectRatio: 4,
              mainAxisSpacing: 12,
              children: playlists.map((pl) {
                final sel = selectedId == pl['id'];
                return GestureDetector(
                  onTap: () => _select(pl['id']!),
                  child: AnimatedContainer(
                    duration: Duration(milliseconds: 180),
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: sel ? Color(0xFF2B756C) : Color(0xFF010101),
                      border: sel ? Border.all(color: Color(0xFFFF7D00), width: 3) : null,
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(backgroundColor: Color(0xFF010101), child: Icon(Icons.album)),
                        SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(pl['title']!, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                              Text(pl['desc']!, style: TextStyle(color: Colors.white70, fontSize: 12)),
                            ],
                          ),
                        ),
                        Icon(Icons.chevron_right)
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          )
        ]),
      ),
    );
  }
}

// ---------- Console Page ----------
class ConsolePage extends StatefulWidget {
  @override
  _ConsolePageState createState() => _ConsolePageState();
}

class _ConsolePageState extends State<ConsolePage> {
  bool playing = false;
  double volume = 0.7;
  bool loop = false;
  String? currentPlaylist;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    setState(() => currentPlaylist = p.getString('selected_playlist') ?? '未选择歌单');
  }

  void _togglePlay() {
    setState(() => playing = !playing);
    HapticFeedback.lightImpact();
  }

  void _next() {
    _showMsg('已跳到下一首');
    HapticFeedback.mediumImpact();
  }

  void _switchPlaylist(String id) async {
    final p = await SharedPreferences.getInstance();
    await p.setString('selected_playlist', id);
    setState(() => currentPlaylist = id);
    _showMsg('已切换歌单');
  }

  void _extend() {
    setState(() => loop = true);
    _showMsg('进入延长段落模式');
  }

  void _restore() {
    setState(() => loop = false);
    _showMsg('已恢复正常播放');
  }

  void _speak() {
    setState(() => volume = 0.2);
    _showMsg('已压低背景音乐，便于主持发言');
  }

  void _restoreVol() {
    setState(() => volume = 0.7);
    _showMsg('已恢复背景音量');
  }

  void _showMsg(String s) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s)));
  }

  Widget _bigButton(String label, Color color, VoidCallback onTap) {
    return ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        primary: color,
        padding: EdgeInsets.symmetric(vertical: 18, horizontal: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      child: Text(label, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text('歌单：${currentPlaylist ?? ''}', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            Text(playing ? '播放中' : '已暂停', style: TextStyle(color: Colors.white70)),
          ]),
          SizedBox(height: 8),
          LinearProgressIndicator(value: 0.3, minHeight: 6, color: Color(0xFFFF7D00), backgroundColor: Colors.white12),
          SizedBox(height: 18),
          Expanded(
            child: GridView.count(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.3,
              children: [
                _bigButton(playing ? '暂停' : '开始', Colors.white, _togglePlay),
                _bigButton('下一首', Colors.white, _next),
                _bigButton('炸一点', Color(0xFFFF7D00), () => _switchPlaylist('bang')),
                _bigButton('稳一下', Color(0xFF2B756C), () => _switchPlaylist('steady')),
                _bigButton('延长段落', Color(0xFF00B39F), _extend),
                _bigButton('恢复播放', Color(0xFF00B39F), _restore),
                _bigButton('我说话', Color(0xFF007AFF), _speak),
                _bigButton('恢复音量', Color(0xFF007AFF), _restoreVol),
              ],
            ),
          ),
          SizedBox(height: 8),
          Row(children: [Icon(Icons.volume_down), Expanded(child: Slider(value: volume, onChanged: (v) => setState(() => volume = v), activeColor: Color(0xFFFF7D00), inactiveColor: Colors.white12)), Icon(Icons.volume_up)]),
        ]),
      ),
    );
  }
}
