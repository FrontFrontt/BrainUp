import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'dart:async';
import 'dart:math';

// ตัวแปร global สำหรับเก็บผลทุกเกม
List<GameResult> globalGameHistory = [];

// ตัวแปร global สำหรับเก็บเวลาสะสม
int globalTimeInSeconds = 0;

void main() {
  runApp(BrainGameApp());
}

// --- หน้าจอสรุปผลคะแนน ---
class SummaryScreen extends StatefulWidget {
  final int totalScore;
  final int totalTimeInSeconds;
  final List<GameResult> gameHistory;
  final List<String> memoryWords;

  SummaryScreen({
    required this.totalScore,
    required this.totalTimeInSeconds,
    required this.gameHistory,
    required this.memoryWords,
  });

  @override
  _SummaryScreenState createState() => _SummaryScreenState();
}

class _SummaryScreenState extends State<SummaryScreen> {
  bool showMemoryQuestion = true;
  int memoryScore = 0;
  Set<String> selectedWords = {}; // ตัวแปรสำหรับเก็บคำที่ผู้ใช้เลือก

  // ฟังก์ชันสำหรับตรวจสอบคำตอบจากเกมจำคำ
  void _checkMemoryAnswer() {
    setState(() {
      // สร้าง Set ของคำที่ถูกต้องจาก widget.memoryWords
      final Set<String> correctWordsSet = Set.from(widget.memoryWords);

      // ตรวจสอบว่า selectedWords มีคำที่ถูกต้องครบถ้วน
      bool containsAllCorrectWords = selectedWords.containsAll(correctWordsSet);

      // ตรวจสอบว่าผู้ใช้ไม่ได้เลือกคำที่ผิด
      bool hasNoWrongWords = selectedWords.every(
        (word) => correctWordsSet.contains(word),
      );

      // เงื่อนไขในการได้คะแนน
      if (containsAllCorrectWords &&
          selectedWords.length == correctWordsSet.length) {
        memoryScore = 10;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("ถูกต้อง! +10 คะแนน"),
            duration: Duration(milliseconds: 800),
          ),
        );
      } else {
        memoryScore = -10;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("ผิดพลาด! -10 คะแนน"),
            duration: Duration(milliseconds: 800),
          ),
        );
      }
      showMemoryQuestion = false;

      // สมมติว่า globalGameHistory มีผลลัพธ์เก่าแล้ว
      int gameIndexToUpdate = 1;

      // หา index ในลิสต์ของเกมที่ต้องการอัปเดต
      int index = globalGameHistory.indexWhere(
        (g) => g.gameIndex == gameIndexToUpdate,
      );

      if (index != -1) {
        // ถ้าเจอแล้ว อัปเดตค่า
        globalGameHistory[index] = GameResult(
          gameIndex: gameIndexToUpdate,
          score: memoryScore,
          isCorrect: memoryScore > 0,
          timeTaken: Duration.zero,
          startTime: DateTime.now(),
          endTime: DateTime.now(),
        );
      } else {
        // ถ้าไม่เจอ เพิ่มเป็นรายการใหม่
        globalGameHistory.add(
          GameResult(
            gameIndex: gameIndexToUpdate,
            score: memoryScore,
            isCorrect: memoryScore > 0,
            timeTaken: Duration.zero,
            startTime: DateTime.now(),
            endTime: DateTime.now(),
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("สรุปคะแนน")),
      body: showMemoryQuestion
          ? _buildMemoryQuestionScreen()
          : _buildFinalSummaryScreen(),
    );
  }

  Widget _buildMemoryQuestionScreen() {
    // สร้างตัวเลือกคำตอบทั้งหมด
    final options = List<String>.from(widget.memoryWords);
    options.addAll(["บ้าน", "รถ", "แมว"]); // ตัวเลือกหลอก
    options.shuffle();

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              "เมื่อตอนเริ่มเกม จำได้ไหมว่ามีคำว่าอะไรบ้าง? (เลือก 3 คำ)",
              style: TextStyle(fontSize: 24),
            ),
            SizedBox(height: 20),
            Wrap(
              spacing: 10,
              children: options.map((option) {
                // เปลี่ยนปุ่มให้สามารถเลือก/ยกเลิกการเลือกได้
                final isSelected = selectedWords.contains(option);
                return ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isSelected ? Colors.green : null,
                  ),
                  onPressed: () {
                    setState(() {
                      if (isSelected) {
                        selectedWords.remove(option);
                      } else {
                        selectedWords.add(option);
                      }
                    });
                  },
                  child: Text(option, style: TextStyle(fontSize: 20)),
                );
              }).toList(),
            ),
            SizedBox(height: 30),
            ElevatedButton(
              onPressed: _checkMemoryAnswer, // เมื่อกดจะทำการตรวจสอบคำตอบ
              child: Text("ยืนยันคำตอบ", style: TextStyle(fontSize: 20)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFinalSummaryScreen() {
    // โค้ดสำหรับแสดงผลสรุปคะแนนสุดท้าย
    int finalScore = widget.totalScore + memoryScore;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text("🎉 เล่นครบทุกเกมแล้ว!", style: TextStyle(fontSize: 24)),
          SizedBox(height: 20),
          Text(
            "คะแนนรวมทั้งหมด: ${finalScore}",
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 10),
          Text(
            "เวลาที่ใช้ทั้งหมด: ${widget.totalTimeInSeconds} วินาที",
            style: TextStyle(fontSize: 16),
          ),
          SizedBox(height: 20),
          ElevatedButton(
            onPressed: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => HomeScreen()),
                (Route<dynamic> route) => false,
              );
            },
            child: Text("เล่นใหม่"),
          ),
        ],
      ),
    );
  }
}

// คลาสหลักของแอป
class BrainGameApp extends StatelessWidget {
  final bool resetHistory;
  BrainGameApp({this.resetHistory = false});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'เกมฝึกสมองผู้สูงอายุ',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: HomeScreen(resetHistory: resetHistory),
    );
  }
}

// --- หน้าจอหลักของแอป ---
class HomeScreen extends StatelessWidget {
  final bool resetHistory;
  HomeScreen({this.resetHistory = false});

  @override
  Widget build(BuildContext context) {
    if (resetHistory) {
      // globalGameHistory.clear();
    }
    return Scaffold(
      backgroundColor: Color(0xFFF8F9FA), // สีพื้นหลังอ่อนๆ
      appBar: AppBar(
        title: Text(
          "เกมฝึกสมองผู้สูงอายุ",
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: Color(0xFF2C3E50),
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(1.0),
          child: Container(color: Color(0xFFE5E5E5), height: 1.0),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // ไอคอนหลัก
              Container(
                margin: EdgeInsets.only(bottom: 32),
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Color(0xFF3498DB).withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.psychology,
                  size: 60,
                  color: Color(0xFF3498DB),
                ),
              ),

              // ข้อความต้อนรับ
              Text(
                "ยินดีต้อนรับ",
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2C3E50),
                  letterSpacing: 0.5,
                ),
              ),
              SizedBox(height: 8),
              Text(
                "เลือกเมนูที่ต้องการ",
                style: TextStyle(
                  fontSize: 16,
                  color: Color(0xFF7F8C8D),
                  letterSpacing: 0.2,
                ),
              ),

              SizedBox(height: 48),

              // ปุ่มเมนูหลัก
              _buildMenuButton(
                context: context,
                icon: Icons.play_circle_fill,
                title: "เริ่มเกม",
                subtitle: "เริ่มต้นฝึกสมอง",
                color: Color(0xFF27AE60),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => GameIntroPage(gameIndex: 1),
                    ),
                  );
                },
              ),

              SizedBox(height: 16),

              _buildMenuButton(
                context: context,
                icon: Icons.help_outline,
                title: "คำอธิบาย",
                subtitle: "วิธีการใช้งาน",
                color: Color(0xFF3498DB),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => AppDescriptionScreen(),
                    ),
                  );
                },
              ),

              SizedBox(height: 16),

              _buildMenuButton(
                context: context,
                icon: Icons.history,
                title: "ประวัติการเล่น",
                subtitle: "ดูผลการเล่นที่ผ่านมา",
                color: Color(0xFF9B59B6),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          HistoryScreen(gameHistory: globalGameHistory),
                    ),
                  );
                },
              ),

              SizedBox(height: 32),

              // ปุ่มออกแอป (แบบ subtle)
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.exit_to_app, size: 18, color: Color(0xFF95A5A6)),
                    SizedBox(width: 8),
                    Text(
                      "ออกจากแอป",
                      style: TextStyle(color: Color(0xFF95A5A6), fontSize: 16),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMenuButton({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return Container(
      width: double.infinity,
      height: 80,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: color,
          elevation: 2,
          shadowColor: Colors.black12,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          padding: EdgeInsets.all(16),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            SizedBox(width: 16),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF2C3E50),
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 14, color: Color(0xFF7F8C8D)),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, color: Color(0xFFBDC3C7), size: 16),
          ],
        ),
      ),
    );
  }
}

// --- หน้าจอใหม่สำหรับประวัติการเล่น ---
class HistoryScreen extends StatelessWidget {
  final List<GameResult> gameHistory;

  HistoryScreen({required this.gameHistory});

  @override
  Widget build(BuildContext context) {
    // คำนวณคะแนนรวมและจำนวนเกมที่ตอบถูก
    final int totalScore = gameHistory.isEmpty
        ? 0
        : gameHistory.map((result) => result.score).reduce((a, b) => a + b);
    final int correctCount = gameHistory.where((game) => game.isCorrect).length;
    final int totalGames = gameHistory.length;

    return Scaffold(
      backgroundColor: Color(0xFFF8F9FA),
      appBar: AppBar(
        title: Text(
          "ประวัติการเล่น",
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: Color(0xFF2C3E50),
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: IconThemeData(color: Color(0xFF2C3E50)),
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(1.0),
          child: Container(color: Color(0xFFE5E5E5), height: 1.0),
        ),
      ),
      body: gameHistory.isEmpty
          ? _buildEmptyState()
          : _buildHistoryList(
              totalScore: totalScore,
              correctCount: correctCount,
              totalGames: totalGames,
            ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Color(0xFF95A5A6).withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.history, size: 60, color: Color(0xFF95A5A6)),
          ),
          SizedBox(height: 24),
          Text(
            "ยังไม่มีประวัติการเล่น",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: Color(0xFF2C3E50),
            ),
          ),
          SizedBox(height: 8),
          Text(
            "เริ่มเล่นเกมเพื่อสร้างประวัติ",
            style: TextStyle(fontSize: 16, color: Color(0xFF7F8C8D)),
          ),
        ],
      ),
    );
  }

  String _getTotalTime() {
    if (gameHistory.isEmpty) return "0";
    int totalSeconds = gameHistory.fold(
      0,
      (sum, h) => sum + h.timeTaken.inSeconds,
    );
    return totalSeconds.toString();
  }

  Widget _buildHistoryList({
    required int totalScore,
    required int correctCount,
    required int totalGames,
  }) {
    return Padding(
      padding: EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // สถิติรวม
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(20),
            margin: EdgeInsets.only(bottom: 24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                _buildStatItem(
                  icon: Icons.score,
                  title: "คะแนนรวม",
                  value: "$totalScore",
                  color: Color(0xFF3498DB),
                ),
                SizedBox(width: 24),
                _buildStatItem(
                  icon: Icons.check_circle,
                  title: "ตอบถูก",
                  value: "$correctCount / $totalGames",
                  color: Color(0xFF27AE60),
                ),
                SizedBox(width: 24),
                _buildStatItem(
                  icon: Icons.timer,
                  title: "เวลารวม",
                  value: "${_getTotalTime()}s",
                  color: Color(0xFF9B59B6),
                ),
              ],
            ),
          ),

          // หัวข้อรายการ
          Text(
            "รายการการเล่น",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Color(0xFF2C3E50),
            ),
          ),
          SizedBox(height: 16),

          // รายการประวัติ
          Expanded(
            child: ListView.builder(
              itemCount: gameHistory.length,
              itemBuilder: (context, index) {
                final result = gameHistory[gameHistory.length - 1 - index];
                return _buildHistoryCard(result, gameHistory.length - index);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
  }) {
    return Expanded(
      child: Column(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2C3E50),
            ),
          ),
          Text(
            title,
            style: TextStyle(fontSize: 12, color: Color(0xFF7F8C8D)),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryCard(GameResult result, int gameNumber) {
    // สร้างรูปแบบสำหรับแสดงเวลา
    final timeFormat = DateFormat('HH:mm:ss');
    final startTimeString = timeFormat.format(result.startTime);
    final endTimeString = timeFormat.format(result.endTime);

    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: result.isCorrect
              ? Color(0xFF27AE60).withOpacity(0.2)
              : Color(0xFFE74C3C).withOpacity(0.2),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // ไอคอนสถานะ
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: result.isCorrect
                      ? Color(0xFF27AE60).withOpacity(0.1)
                      : Color(0xFFE74C3C).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  result.isCorrect ? Icons.check : Icons.close,
                  color: result.isCorrect
                      ? Color(0xFF27AE60)
                      : Color(0xFFE74C3C),
                  size: 20,
                ),
              ),
              SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "เกมที่ $gameNumber",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF2C3E50),
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      result.isCorrect ? "ถูกต้อง" : "ผิดพลาด",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: result.isCorrect
                            ? Color(0xFF27AE60)
                            : Color(0xFFE74C3C),
                      ),
                    ),
                  ],
                ),
              ),
              // แสดงคะแนน
              Row(
                children: [
                  Icon(Icons.star, size: 16, color: Color(0xFF7F8C8D)),
                  SizedBox(width: 4),
                  Text(
                    "${result.score} คะแนน",
                    style: TextStyle(fontSize: 14, color: Color(0xFF7F8C8D)),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: 12),
          Divider(color: Color(0xFFE5E5E5)),
          SizedBox(height: 12),
          // ข้อมูลเวลา
          Row(
            children: [
              Icon(Icons.access_time, size: 16, color: Color(0xFF7F8C8D)),
              SizedBox(width: 8),
              Text(
                "เริ่ม: $startTimeString",
                style: TextStyle(fontSize: 14, color: Color(0xFF7F8C8D)),
              ),
              Spacer(),
              Text(
                "สิ้นสุด: $endTimeString",
                style: TextStyle(fontSize: 14, color: Color(0xFF7F8C8D)),
              ),
            ],
          ),
          SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.timer, size: 16, color: Color(0xFF7F8C8D)),
              SizedBox(width: 8),
              Text(
                "เวลาทั้งหมด: ${result.timeTaken.inSeconds} วินาที",
                style: TextStyle(fontSize: 14, color: Color(0xFF7F8C8D)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  int _getAverageTime() {
    if (gameHistory.isEmpty) return 0;
    final totalSeconds = gameHistory
        .map((game) => game.timeTaken.inSeconds)
        .reduce((a, b) => a + b);
    return (totalSeconds / gameHistory.length).round();
  }
}

// --- หน้าจอแสดงคำอธิบายก่อนเริ่มเกม ---
class GameIntroPage extends StatelessWidget {
  final int gameIndex;
  GameIntroPage({required this.gameIndex});

  // รายละเอียดของเกมแต่ละเกม
  final List<Map<String, String>> gameDetails = [
    {
      "title": "เกมที่ 1: เกมจำคำ (Echo Recall)",
      "description": "จดจำคำต่อไปนี้ไว้นะ เราจะกลับมาถามหลังเล่นเกมจบ",
    },
    {
      "title": "เกมที่ 2: ปาลูกโป่งตามสี (Balloon pop)",
      "description":
          "เมื่อเริ่มเกม จะมีลูกโป่งหลายสีลอยขึ้นมา ผู้เล่นต้องปาลูกโป่งเฉพาะสีที่กำหนด",
    },
    {
      "title": "เกมที่ 3: จำลำดับไฟ (Simon Says)",
      "description":
          "เมื่อเริ่มเกมจะมีจุดสี 4 สีเรียงกัน จะให้เวลาจดจำ 5 วินาที จากนั้นผู้เล่นจะต้องกดเรียงสีตามลำดับการเรียงสีที่ถูกต้อง",
    },
    {
      "title": "เกมที่ 4: หาสิ่งของที่หายไป (Missing item Match)",
      "description":
          "เมื่อเริ่มเกมจะมีรูปสิ่งของ 4 ชนิดแสดงขึ้นมา จากนั้นจะมีรูปหนึ่งหายไป ผู้เล่นจะต้องจำรูปภาพและเลือกตัวเลือกรูปภาพที่หายไปให้ถูกต้อง",
    },
    {
      "title": "เกมที่ 5: สีออกเสียง (Color Clash)",
      "description":
          "เมื่อเริ่มเกมจะมีคำปรากฎขึ้นมา ให้คุณตอบสีที่ถูกต้อง ตามสีตัวอักษรในคำนั้น อย่าอ่านตัวอักษร",
    },
  ];

  @override
  Widget build(BuildContext context) {
    // ป้องกันการเข้าถึง index ที่เกิน
    final details = gameDetails.length > gameIndex - 1
        ? gameDetails[gameIndex - 1]
        : null;

    if (details == null) {
      return Scaffold(
        appBar: AppBar(title: Text("ผิดพลาด")),
        body: Center(child: Text("ไม่พบคำอธิบายสำหรับเกมนี้")),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(details["title"]!),
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                details["title"]!,
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 20),
              Text(details["description"]!, style: TextStyle(fontSize: 18)),
              SizedBox(height: 40),
              // ปุ่มสำหรับเริ่มเล่นเกม
              ElevatedButton(
                child: Text("เริ่มเล่นเกม"),
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => GamePage(gameIndex: gameIndex),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// คลาสสำหรับจัดเก็บผลการเล่นแต่ละเกม
class GameResult {
  final int gameIndex;
  final int score;
  final bool isCorrect;
  final Duration timeTaken;
  final DateTime startTime;
  final DateTime endTime;

  GameResult({
    required this.gameIndex,
    required this.score,
    required this.isCorrect,
    required this.timeTaken,
    required this.startTime,
    required this.endTime,
  });
}

// คลาสจัดการหน้าจอเกมและ logic ของเกมทั้งหมด
class GamePage extends StatefulWidget {
  final int gameIndex;
  GamePage({required this.gameIndex});

  @override
  _GamePageState createState() => _GamePageState();
}

class _GamePageState extends State<GamePage> {
  DateTime? startTime;
  DateTime? endTime; // เพิ่ม: เวลาสิ้นสุดของเกม
  bool isGameEnded = false;
  int score = 0;
  String message = "";
  final random = Random();

  // สถานะสำหรับเกมต่างๆ
  // เกมที่ 1: จำคำ
  List<String> memoryWords = ["ภูเขา", "ดอกไม้", "ทะเล"];
  bool showWords = true;
  String? correctMemoryWord;

  // เกมที่ 2: ปาลูกโป่ง
  Color targetBalloonColor = Colors.red;
  // แก้ไข: สร้างตัวแปรสำหรับเก็บรายการลูกโป่งทั้งหมด
  List<Color> allBalloons = [];

  // เกมที่ 3: Simon Says
  List<Color> simonSequence = [];
  List<Color> simonUserInput = [];
  bool isPlayingSimon = false;
  bool isShowingSimon = true;

  // เกมที่ 4: Missing Item
  List<String> allItems = [
    "📱",
    "💡",
    "📚",
    "⌚",
    "🚗",
    "🏠",
    "🌳",
    "🍎",
    "🎈",
    "🔑",
  ];
  String? missingItem;
  List<String>? selectedItems; // รายการที่ถูกสุ่มมา 4 ชิ้น
  List<String>?
  shownItemsForGuessing; // รายการสำหรับแสดงในขั้นตอนตอบคำถาม (มีช่องว่าง)
  bool isShowingItems = true; // เริ่มต้นด้วยการแสดงสิ่งของให้จำ

  // เกมที่ 5: Stroop Color Game
  List<Map<String, dynamic>> stroopWords = [
    {"text": "แดง", "color": Colors.purple, "answer": "ม่วง"},
    {"text": "ฟ้า", "color": Colors.green, "answer": "เขียว"},
    {"text": "เหลือง", "color": Colors.blue, "answer": "น้ำเงิน"},
    {"text": "เขียว", "color": Colors.red, "answer": "แดง"},
    {"text": "น้ำเงิน", "color": Colors.yellow, "answer": "เหลือง"},
  ];
  int stroopIndex = 0;

  @override
  void initState() {
    super.initState();
    startTime = DateTime.now(); // เริ่มจับเวลาเมื่อเข้าเกม
    _setupGame();
  }

  // ตั้งค่าเริ่มต้นของแต่ละเกม
  void _setupGame() {
    setState(() {
      isGameEnded = false;
      message = "";
      switch (widget.gameIndex) {
        case 1:
          showWords = true;
          correctMemoryWord = memoryWords[random.nextInt(memoryWords.length)];
          break;
        case 2:
          // แก้ไข: ตั้งค่าลูกโป่งทั้งหมด
          _generateBalloons();
          break;
        case 3:
          _generateSimonSequence();
          break;
        case 4:
          // สุ่มไอเท็มมา 4 ชิ้นจากทั้งหมด 10 ชิ้น
          allItems.shuffle();
          selectedItems = allItems.sublist(0, 4);

          // สุ่มเลือกไอเท็มที่หายไป 1 ชิ้นจาก 4 ชิ้นที่สุ่มมา
          missingItem = selectedItems![random.nextInt(selectedItems!.length)];

          // สร้างรายการสำหรับแสดงผลในขั้นตอนที่สอง โดยแทนที่ไอเท็มที่หายไปด้วยช่องว่าง
          shownItemsForGuessing = List.from(selectedItems!);
          int missingIndex = shownItemsForGuessing!.indexOf(missingItem!);
          shownItemsForGuessing![missingIndex] = "___";
          break;
        case 5:
          stroopIndex = 0;
          stroopWords.shuffle();
          break;
      }
    });
  }

  // ฟังก์ชันสำหรับสร้างลูกโป่งแบบสุ่ม
  void _generateBalloons() {
    allBalloons.clear();
    final List<Color> balloonColors = [
      Colors.red,
      Colors.green,
      Colors.blue,
      Colors.yellow,
    ];
    targetBalloonColor = balloonColors[random.nextInt(balloonColors.length)];
    // เพิ่มลูกโป่งสีเป้าหมาย 5 ลูก
    for (int i = 0; i < 5; i++) {
      allBalloons.add(targetBalloonColor);
    }
    // เพิ่มลูกโป่งสีอื่นๆ อย่างละ 5 ลูก
    for (var color in balloonColors) {
      if (color != targetBalloonColor) {
        for (int i = 0; i < 5; i++) {
          allBalloons.add(color);
        }
      }
    }
    allBalloons.shuffle(); // สลับตำแหน่งลูกโป่งทั้งหมด
  }

  // ฟังก์ชันสำหรับจบเกมและไปหน้าถัดไป
  void _finishGame() {
    endTime = DateTime.now();
    final duration = endTime!.difference(startTime!);

    // เพิ่มเวลาเกมนี้ไปยังเวลาสะสม
    globalTimeInSeconds += duration.inSeconds;

    // บันทึกผลของเกมปัจจุบัน
    globalGameHistory.add(
      GameResult(
        gameIndex: widget.gameIndex,
        score: score,
        isCorrect: score > 0,
        timeTaken: duration,
        startTime: startTime!,
        endTime: endTime!,
      ),
    );

    // คำนวณคะแนนรวม
    int totalScore = globalGameHistory.fold(0, (sum, h) => sum + h.score);

    print("เกมที่ ${widget.gameIndex} ใช้เวลา: ${duration.inSeconds} วินาที");
    print("เวลาสะสมทั้งหมด: $globalTimeInSeconds วินาที");
    print("คะแนนรวมทั้งหมด: $totalScore");

    if (widget.gameIndex < 5) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => GameIntroPage(gameIndex: widget.gameIndex + 1),
        ),
      );
    } else {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) => SummaryScreen(
            totalScore: totalScore,
            totalTimeInSeconds: globalTimeInSeconds,
            gameHistory: globalGameHistory,
            memoryWords: memoryWords,
          ),
        ),
        (Route<dynamic> route) => false,
      );
    }
  }

  // ฟังก์ชันสำหรับตรวจสอบคำตอบและอัปเดตสถานะเกม
  void _checkAnswer(bool isCorrect, int points) {
    setState(() {
      if (isCorrect) {
        score += points;
        message = "ถูกต้อง! +$points คะแนน";
      } else {
        score -= points;
        message = "ผิดพลาด! -$points คะแนน";
      }
      isGameEnded = true;
    });

    // แสดง SnackBar แบบสั้น ๆ
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: Duration(milliseconds: 800), // แสดงแค่ 0.8 วินาที
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Widget gameContent;
    String title = "เกมที่ ${widget.gameIndex}";

    switch (widget.gameIndex) {
      case 1:
        title = "เกมที่ 1: จำคำ";
        gameContent = _buildMemoryWordGame();
        break;
      case 2:
        title = "เกมที่ 2: ปาลูกโป่ง";
        gameContent = _buildBalloonPopGame();
        break;
      case 3:
        title = "เกมที่ 3: Simon Says";
        gameContent = _buildSimonSaysGame();
        break;
      case 4:
        title = "เกมที่ 4: หาสิ่งของที่หายไป";
        gameContent = _buildMissingItemGame();
        break;
      case 5:
        title = "เกมที่ 5: สีออกเสียง";
        gameContent = _buildStroopColorGame();
        break;
      default:
        gameContent = Center(child: Text("ไม่พบเกมนี้"));
        break;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        leading: IconButton(
          icon: Icon(Icons.close),
          onPressed: () =>
              Navigator.popUntil(context, (route) => route.isFirst),
        ),
      ),
      body: gameContent,
    );
  }

  // ---------- Logic เกมที่ 1: จำคำ ----------
  Widget _buildMemoryWordGame() {
    if (showWords) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text("จำคำต่อไปนี้:", style: TextStyle(fontSize: 24)),
            SizedBox(height: 20),
            ...memoryWords.map(
              (word) => Text(word, style: TextStyle(fontSize: 40)),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                _finishGame(); // เมื่อกดปุ่ม 'เริ่มเล่นเกม' จะข้ามไปเกมที่ 2 เลย
              },
              child: Text("เริ่มเล่นเกม"),
            ),
          ],
        ),
      );
    }
    return SizedBox.shrink();
  }

  // ---------- Logic เกมที่ 2: ปาลูกโป่ง ----------
  Widget _buildBalloonPopGame() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            "เป้าหมาย: ปาลูกโป่งสี${_colorName(targetBalloonColor)}",
            style: TextStyle(fontSize: 24),
          ),
          SizedBox(height: 20),
          Expanded(
            child: GridView.builder(
              padding: EdgeInsets.all(16),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
              ),
              itemCount: allBalloons.length,
              itemBuilder: (context, index) {
                final color = allBalloons[index];
                return GestureDetector(
                  // แก้ไข: เพิ่มการตรวจสอบ isGameEnded เพื่อไม่ให้กดได้เมื่อเกมจบ
                  onTap: isGameEnded
                      ? null
                      : () {
                          if (color == targetBalloonColor) {
                            setState(() {
                              allBalloons.removeAt(index);
                              score += 5;
                              message = "ถูกต้อง! +5 คะแนน";

                              if (allBalloons
                                  .where((c) => c == targetBalloonColor)
                                  .isEmpty) {
                                isGameEnded = true;
                                message = "ยอดเยี่ยม! ครบแล้ว!";
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(message),
                                    duration: const Duration(milliseconds: 800),
                                  ),
                                );
                                _finishGame();
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(message),
                                    duration: const Duration(milliseconds: 800),
                                  ),
                                );
                              }
                            });
                          } else {
                            // กดผิด
                            setState(() {
                              score -= 5; // หัก 5 คะแนนเมื่อกดผิด
                              message = "ผิดพลาด! -5 คะแนน";
                            });
                            ScaffoldMessenger.of(
                              context,
                            ).showSnackBar(SnackBar(content: Text(message)));
                          }
                        },
                  child: Container(
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                    ),
                  ),
                );
              },
            ),
          ),
          SizedBox(height: 30),
          ElevatedButton(
            child: Text("เล่นเกมถัดไป"),
            onPressed: isGameEnded ? _finishGame : null,
          ),
        ],
      ),
    );
  }

  // ฟังก์ชันแปลงสีเป็นชื่อ
  String _colorName(Color color) {
    if (color == Colors.red) return "แดง";
    if (color == Colors.green) return "เขียว";
    if (color == Colors.blue) return "น้ำเงิน";
    if (color == Colors.yellow) return "เหลือง";
    return "สีอื่น";
  }

  // ---------- Logic เกมที่ 3: Simon Says ----------
  void _generateSimonSequence() {
    final colors = [Colors.red, Colors.green, Colors.blue, Colors.yellow];
    simonSequence = List.generate(
      4,
      (_) => colors[random.nextInt(colors.length)],
    );
    simonUserInput = [];
    isShowingSimon = true;
    Future.delayed(Duration(seconds: 5), () {
      setState(() {
        isShowingSimon = false;
        isPlayingSimon = true;
      });
    });
  }

  Widget _buildSimonSaysGame() {
    // กำหนดข้อความนำตามสถานะของเกม
    String instructionText = isShowingSimon
        ? "จำลำดับสีต่อไปนี้"
        : "กดเรียงสีให้ถูกต้อง";

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(instructionText, style: TextStyle(fontSize: 24)),
          SizedBox(height: 20),

          // ถ้าแสดงลำดับสีของเกม
          if (isShowingSimon)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: simonSequence.map((color) {
                return Container(
                  margin: EdgeInsets.all(8),
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                );
              }).toList(),
            )
          else
            Column(
              children: [
                // แสดงสีที่ผู้เล่นเลือกไปแล้ว
                if (simonUserInput.isNotEmpty)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: simonUserInput.map((color) {
                      return Container(
                        margin: EdgeInsets.all(4),
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                        ),
                      );
                    }).toList(),
                  ),
                SizedBox(height: 10),

                // แสดงปุ่มสีให้ผู้เล่นกด
                Wrap(
                  spacing: 10,
                  children:
                      [
                        Colors.red,
                        Colors.green,
                        Colors.blue,
                        Colors.yellow,
                      ].map((color) {
                        return GestureDetector(
                          onTap: isGameEnded || !isPlayingSimon
                              ? null
                              : () {
                                  setState(() {
                                    simonUserInput.add(color);
                                    if (simonUserInput.length ==
                                        simonSequence.length) {
                                      bool correct = true;
                                      for (
                                        int i = 0;
                                        i < simonSequence.length;
                                        i++
                                      ) {
                                        if (simonSequence[i] !=
                                            simonUserInput[i])
                                          correct = false;
                                      }
                                      _checkAnswer(correct, 20);
                                      isPlayingSimon = false;
                                    }
                                  });
                                },
                          child: Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                            ),
                          ),
                        );
                      }).toList(),
                ),
              ],
            ),

          SizedBox(height: 30),
          ElevatedButton(
            child: Text("เล่นเกมถัดไป"),
            onPressed: isGameEnded ? _finishGame : null,
          ),
        ],
      ),
    );
  }

  // ---------- Logic เกมที่ 4: หาสิ่งของที่หายไป ----------
  Widget _buildMissingItemGame() {
    String instructionText = isShowingItems
        ? "จำสิ่งของไว้นะ"
        : "จำได้ไหมอะไรหายไป?";

    // สร้างชุดคำตอบสุ่ม 4 ตัวเลือก
    final List<String> answerOptions = [];
    final List<String> tempItems = List.from(allItems);
    tempItems.remove(missingItem);
    tempItems.shuffle();
    answerOptions.add(missingItem!);
    answerOptions.addAll(tempItems.sublist(0, 3));
    answerOptions.shuffle();

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(instructionText, style: TextStyle(fontSize: 24)),
          SizedBox(height: 20),

          if (isShowingItems)
            // แสดงไอเท็มที่ถูกสุ่มมา 4 ชิ้นให้ผู้ใช้จำ
            Text(selectedItems!.join("   "), style: TextStyle(fontSize: 60)),

          SizedBox(height: 20),

          if (!isShowingItems)
            // แสดงไอเท็ม 3 ชิ้นพร้อมช่องว่าง
            Text(
              shownItemsForGuessing!.join("   "),
              style: TextStyle(fontSize: 60),
            ),

          SizedBox(height: 20),

          if (!isShowingItems)
            Wrap(
              spacing: 10,
              children: answerOptions.map((item) {
                return ElevatedButton(
                  onPressed: isGameEnded
                      ? null
                      : () {
                          _checkAnswer(item == missingItem, 25);
                        },
                  child: Text(item, style: TextStyle(fontSize: 40)),
                );
              }).toList(),
            ),

          SizedBox(height: 30),

          if (isShowingItems)
            ElevatedButton(
              child: Text("เริ่ม"),
              onPressed: () {
                setState(() {
                  isShowingItems = false;
                });
              },
            )
          else
            ElevatedButton(
              child: Text("เล่นเกมถัดไป"),
              onPressed: isGameEnded ? _finishGame : null,
            ),
        ],
      ),
    );
  }

  // Logic เกมที่ 5: สีออกเสียง
  Widget _buildStroopColorGame() {
    if (stroopIndex >= stroopWords.length) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text("คุณเล่นเกมนี้จบแล้ว!", style: TextStyle(fontSize: 24)),
            SizedBox(height: 20),
            // ปุ่มนี้ควรเรียก _finishGame() เพื่อนำไปหน้า SummaryScreen
            ElevatedButton(child: Text("จบเกม"), onPressed: _finishGame),
          ],
        ),
      );
    }
    var word = stroopWords[stroopIndex];
    final List<String> options = [
      "แดง",
      "เขียว",
      "น้ำเงิน",
      "ม่วง",
      "ฟ้า",
      "เหลือง",
    ];

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text("ตอบตามสีตัวอักษร!", style: TextStyle(fontSize: 20)),
          SizedBox(height: 20),
          Text(
            word["text"],
            style: TextStyle(fontSize: 50, color: word["color"]),
          ),
          SizedBox(height: 20),
          Wrap(
            spacing: 10,
            children: options.map((opt) {
              return ElevatedButton(
                onPressed: () {
                  bool correct = opt == word["answer"];
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(correct ? "ถูกต้อง!" : "ผิด"),
                      duration: const Duration(
                        milliseconds: 800,
                      ), // แสดง 0.8 วินาที
                    ),
                  );
                  if (correct && stroopIndex < stroopWords.length) {
                    setState(() {
                      score += 30;
                      stroopIndex++;
                    });
                  } else {
                    setState(() {
                      score -= 15;
                      stroopIndex++;
                    });
                  }
                },
                child: Text(opt),
              );
            }).toList(),
          ),
          SizedBox(height: 30),
          ElevatedButton(
            child: Text(
              stroopIndex >= stroopWords.length - 1 ? "จบเกม" : "เล่นเกมถัดไป",
            ),
            onPressed: () {
              if (stroopIndex >= stroopWords.length - 1) {
                _finishGame();
              } else {
                setState(() {
                  stroopIndex++;
                });
              }
            },
          ),
        ],
      ),
    );
  }
}

// --- หน้าจอใหม่สำหรับคำอธิบายแอป ---
class AppDescriptionScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF8F9FA),
      appBar: AppBar(
        title: Text(
          "คำอธิบายแอป",
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: Color(0xFF2C3E50),
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: IconThemeData(color: Color(0xFF2C3E50)),
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(1.0),
          child: Container(color: Color(0xFFE5E5E5), height: 1.0),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ไอคอนและหัวข้อหลัก
            Center(
              child: Column(
                children: [
                  Container(
                    padding: EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFF3498DB), Color(0xFF9B59B6)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.psychology,
                      size: 48,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 24),
                  Text(
                    "เกมฝึกสมองผู้สูงอายุ",
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2C3E50),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 8),
                  Text(
                    "แอปพลิเคชันเพื่อสุขภาพสมอง",
                    style: TextStyle(fontSize: 16, color: Color(0xFF7F8C8D)),
                  ),
                ],
              ),
            ),

            SizedBox(height: 40),

            // วัตถุประสงค์
            _buildInfoCard(
              icon: Icons.flag,
              title: "วัตถุประสงค์",
              content:
                  "แอปพลิเคชันนี้ถูกออกแบบมาเพื่อช่วยฝึกสมองสำหรับผู้สูงอายุ เพื่อกระตุ้นและพัฒนาความสามารถทางสมองในด้านต่างๆ",
              color: Color(0xFF3498DB),
            ),

            SizedBox(height: 16),

            // ประโยชน์
            _buildInfoCard(
              icon: Icons.health_and_safety,
              title: "ประโยชน์ที่ได้รับ",
              content:
                  "• เสริมสร้างความจำระยะสั้นและระยะยาว\n• พัฒนาการจดจ่อและสมาธิ\n• ฝึกการประสานงานระหว่างตาและมือ\n• ช่วยชะลอการเสื่อมของสมอง",
              color: Color(0xFF27AE60),
            ),

            SizedBox(height: 16),

            // การป้องกัน
            _buildInfoCard(
              icon: Icons.shield,
              title: "การป้องกันโรค",
              content:
                  "การฝึกสมองอย่างสม่ำเสมอช่วยลดความเสี่ยงในการเกิดโรคอัลไซเมอร์และโรคสมองเสื่อม โดยการกระตุ้นเซลล์สมองให้ทำงานอยู่เสมอ",
              color: Color(0xFF9B59B6),
            ),

            SizedBox(height: 16),

            // วิธีการใช้งาน
            _buildInfoCard(
              icon: Icons.touch_app,
              title: "วิธีการใช้งาน",
              content:
                  "1. กดปุ่ม \"เริ่มเกม\" เพื่อเริ่มต้น\n2. อ่านคำแนะนำในแต่ละเกม\n3. เล่นเกมตามคำสั่ง\n4. ดูผลคะแนนและเวลาที่ใช้",
              color: Color(0xFFE67E22),
            ),

            SizedBox(height: 32),

            // ข้อแนะนำ
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xFFF39C12).withOpacity(0.1),
                    Color(0xFFE67E22).withOpacity(0.1),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Color(0xFFF39C12).withOpacity(0.3)),
              ),
              child: Column(
                children: [
                  Icon(Icons.lightbulb, color: Color(0xFFF39C12), size: 32),
                  SizedBox(height: 12),
                  Text(
                    "คำแนะนำ",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF2C3E50),
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    "ควรเล่นเกมวันละ 15-30 นาที เพื่อผลลัพธ์ที่ดีที่สุด และไม่ควรเล่นต่อเนื่องนานเกินไป",
                    style: TextStyle(
                      fontSize: 14,
                      color: Color(0xFF7F8C8D),
                      height: 1.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required String content,
    required Color color,
  }) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.2)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              SizedBox(width: 12),
              Text(
                title,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF2C3E50),
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          Text(
            content,
            style: TextStyle(
              fontSize: 15,
              color: Color(0xFF5D6D7E),
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}
