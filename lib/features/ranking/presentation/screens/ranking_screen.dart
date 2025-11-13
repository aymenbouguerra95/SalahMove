import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../domain/viewmodels/ranking_viewmodel.dart';

class RankingScreen extends StatefulWidget {
  const RankingScreen({super.key});

  @override
  State<RankingScreen> createState() => _RankingScreenState();
}

class _RankingScreenState extends State<RankingScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<RankingViewModel>(context, listen: false).loadRankings();
    });
  }

  @override
  Widget build(BuildContext context) {
    final rankingVM = Provider.of<RankingViewModel>(context);

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF2E7D32),
              Colors.white,
            ],
            stops: [0.0, 0.25],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.emoji_events, color: Colors.amber, size: 32),
                    SizedBox(width: 12),
                    Text(
                      'لوحة المتصدرين',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),

              if (rankingVM.isLoading)
                Expanded(
                  child: Center(child: CircularProgressIndicator(color: Colors.white)),
                )
              else if (rankingVM.topUsers.isEmpty)
                Expanded(
                  child: Center(
                    child: Text(
                      'لا يوجد مستخدمون بعد',
                      style: TextStyle(color: Colors.white, fontSize: 18),
                    ),
                  ),
                )
              else
                Expanded(
                  child: Column(
                    children: [
                      // Top 3 Podium
                      if (rankingVM.topUsers.length >= 3)
                        _buildPodium(rankingVM.topUsers),

                      SizedBox(height: 20),

                      // My Rank Card
                      if (rankingVM.myProfile != null)
                        _buildMyRankCard(rankingVM.myProfile!, rankingVM.myRank),

                      SizedBox(height: 16),

                      // Ranking List
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.only(
                              topLeft: Radius.circular(30),
                              topRight: Radius.circular(30),
                            ),
                          ),
                          child: ListView.builder(
                            padding: EdgeInsets.only(top: 20, left: 16, right: 16, bottom: 16),
                            itemCount: rankingVM.topUsers.length,
                            itemBuilder: (context, index) {
                              final user = rankingVM.topUsers[index];
                              final isMe = user['id'] == rankingVM.userId;
                              
                              return _buildRankCard(user, index + 1, isMe);
                            },
                          ),
                        ),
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

  Widget _buildPodium(List<Map<String, dynamic>> topUsers) {
    final first = topUsers.length > 0 ? topUsers[0] : null;
    final second = topUsers.length > 1 ? topUsers[1] : null;
    final third = topUsers.length > 2 ? topUsers[2] : null;

    return Container(
      height: 200,
      padding: EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Second Place
          if (second != null)
            Expanded(
              child: _buildPodiumItem(
                user: second,
                rank: 2,
                height: 140,
                color: Colors.grey.shade400,
              ),
            ),
          SizedBox(width: 8),
          // First Place
          if (first != null)
            Expanded(
              child: _buildPodiumItem(
                user: first,
                rank: 1,
                height: 180,
                color: Colors.amber,
              ),
            ),
          SizedBox(width: 8),
          // Third Place
          if (third != null)
            Expanded(
              child: _buildPodiumItem(
                user: third,
                rank: 3,
                height: 120,
                color: Colors.brown.shade400,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPodiumItem({
    required Map<String, dynamic> user,
    required int rank,
    required double height,
    required Color color,
  }) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        // Avatar
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: color, width: 3),
          ),
          child: ClipOval(
            child: user['photoUrl'] != null
                ? CachedNetworkImage(
                    imageUrl: user['photoUrl'],
                    fit: BoxFit.cover,
                    errorWidget: (c, u, e) => Icon(Icons.person, size: 30),
                  )
                : Icon(Icons.person, size: 30),
          ),
        ),
        SizedBox(height: 8),
        // Name
        Text(
          user['displayName'] ?? 'مستخدم',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        SizedBox(height: 4),
        // Points
        Text(
          '${user['totalPoints'] ?? 0} 💎',
          style: TextStyle(
            fontSize: 11,
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 8),
        // Podium
        Container(
          height: height,
          decoration: BoxDecoration(
            color: color.withOpacity(0.8),
            borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
          ),
          child: Center(
            child: Text(
              rank == 1 ? '🥇' : rank == 2 ? '🥈' : '🥉',
              style: TextStyle(fontSize: 40),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMyRankCard(Map<String, dynamic> myProfile, int rank) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF43A047), Color(0xFF66BB6A)],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Rank
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(
                '#$rank',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2E7D32),
                ),
              ),
            ),
          ),
          SizedBox(width: 16),
          // Avatar
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
            ),
            child: ClipOval(
              child: myProfile['photoUrl'] != null
                  ? CachedNetworkImage(
                      imageUrl: myProfile['photoUrl'],
                      fit: BoxFit.cover,
                      errorWidget: (c, u, e) => Icon(Icons.person),
                    )
                  : Icon(Icons.person),
            ),
          ),
          SizedBox(width: 16),
          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  myProfile['displayName'] ?? 'أنا',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                Text(
                  '${myProfile['totalPoints'] ?? 0} نقطة',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white.withOpacity(0.9),
                  ),
                ),
              ],
            ),
          ),
          // Trophy
          Icon(Icons.emoji_events, color: Colors.amber, size: 32),
        ],
      ),
    );
  }

  Widget _buildRankCard(Map<String, dynamic> user, int rank, bool isMe) {
    Color rankColor = Colors.grey.shade600;
    if (rank == 1) rankColor = Colors.amber;
    else if (rank == 2) rankColor = Colors.grey.shade400;
    else if (rank == 3) rankColor = Colors.brown.shade400;

    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isMe ? Color(0xFF2E7D32).withOpacity(0.1) : Colors.grey.shade50,
        borderRadius: BorderRadius.circular(16),
        border: isMe ? Border.all(color: Color(0xFF2E7D32), width: 2) : null,
      ),
      child: Row(
        children: [
          // Rank Number
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: rankColor.withOpacity(0.2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Text(
                '#$rank',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: rankColor,
                ),
              ),
            ),
          ),
          SizedBox(width: 12),
          // Avatar
          Container(
            width: 45,
            height: 45,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: rankColor, width: 2),
            ),
            child: ClipOval(
              child: user['photoUrl'] != null
                  ? CachedNetworkImage(
                      imageUrl: user['photoUrl'],
                      fit: BoxFit.cover,
                      errorWidget: (c, u, e) => Icon(Icons.person, size: 24),
                    )
                  : Icon(Icons.person, size: 24),
            ),
          ),
          SizedBox(width: 12),
          // User Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user['displayName'] ?? 'مستخدم',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: isMe ? Color(0xFF2E7D32) : Colors.black87,
                  ),
                ),
                Text(
                  '${user['completedTasks'] ?? 0} تمرين مكتمل',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
          // Points
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${user['totalPoints'] ?? 0}',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.amber.shade700,
                ),
              ),
              Text(
                'نقطة',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}