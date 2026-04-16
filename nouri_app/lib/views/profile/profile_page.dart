import 'package:flutter/material.dart';
import 'package:nouri_app/constants/color_manager.dart';
import 'package:nouri_app/views/profile/settings_page.dart';
import 'package:nouri_app/models/user_model.dart';
import 'package:nouri_app/api/pis.dart';

class ProfilePage extends StatefulWidget {
  final NouriUser? user; // Optional: if null, show current user's profile

  const ProfilePage({super.key, this.user});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool _isFollowing = false; // Track follow state for other users
  int _selectedTabIndex = 0; // 0: Post, 1: Collection, 2: Recipes

  // Get the user to display (passed user or current user)
  NouriUser? get _displayUser {
    if (widget.user != null) {
      return widget.user;
    }
    // Return current user (APIs.me) - dummy data for now
    return null; // Will use dummy data if APIs.me not available
  }

  // Check if viewing own profile
  bool get _isOwnProfile {
    if (widget.user == null) return true; // No user passed = own profile
    try {
      final currentUser = APIs.auth.currentUser;
      if (currentUser == null) return true; // No current user = assume own
      return widget.user!.id == currentUser.uid;
    } catch (e) {
      return true; // Error accessing user = assume own
    }
  }

  @override
  Widget build(BuildContext context) {
    // Use passed user data or dummy data
    final String userName = _displayUser?.name ?? "John Doe";
    final String userBio = _displayUser?.bio ?? 
        "🧑‍🍳 Chef John Doe | Passion for authentic flavors and creations that tell stories. ✨";
    final String? userImage = (_displayUser?.image != null && 
        _displayUser!.image.isNotEmpty && 
        _displayUser!.image != 'null') 
        ? _displayUser!.image 
        : null;
    final int recipesCount = _displayUser?.recipesCount ?? 5;
    final int followingCount = _displayUser?.followingCount ?? 10;
    final int followersCount = _displayUser?.followersCount ?? 4999;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 20),
            
            // Profile Picture (Centered)
            CircleAvatar(
              radius: 50,
              backgroundColor: ColorManager.primaryColor.withOpacity(0.1),
              backgroundImage: userImage != null ? NetworkImage(userImage) : null,
              child: userImage == null
                  ? const Icon(
                      Icons.person,
                      color: ColorManager.primaryColor,
                      size: 50,
                    )
                  : null,
            ),
            
            const SizedBox(height: 16),
            
            // User Name
            Text(
              userName,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                fontFamily: 'GillSans',
                color: Colors.black87,
              ),
            ),
            
            const SizedBox(height: 8),
            
            // Bio
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Text(
                userBio,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.grey.shade700,
                  fontSize: 14,
                  fontFamily: 'GillSans',
                  height: 1.4,
                ),
              ),
            ),
            
            const SizedBox(height: 20),
            
            // Stats Row
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _StatItem(
                  count: recipesCount.toString(),
                  label: 'Recipes',
                ),
                Container(
                  width: 1,
                  height: 30,
                  color: Colors.grey.shade300,
                  margin: const EdgeInsets.symmetric(horizontal: 20),
                ),
                _StatItem(
                  count: followingCount.toString(),
                  label: 'Following',
                ),
                Container(
                  width: 1,
                  height: 30,
                  color: Colors.grey.shade300,
                  margin: const EdgeInsets.symmetric(horizontal: 20),
                ),
                _StatItem(
                  count: followersCount.toString(),
                  label: 'Followers',
                ),
              ],
            ),
            
            const SizedBox(height: 24),
            
            // Action Button (Follow/Unfollow or Edit Profile + Settings)
            if (_isOwnProfile)
              // Own Profile: Edit Profile + Settings
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Edit profile coming soon'),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: ColorManager.primaryColor,
                          foregroundColor: Colors.white,
                          minimumSize: const Size(double.infinity, 45),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: const Text(
                          'Edit Profile',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            fontFamily: 'GillSans',
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    IconButton(
                      icon: const Icon(Icons.settings, color: Colors.black87),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const SettingsScreen(),
                          ),
                        );
                      },
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.grey.shade100,
                        padding: const EdgeInsets.all(12),
                      ),
                    ),
                  ],
                ),
              )
            else
              // Other User: Follow/Unfollow Button
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _isFollowing = !_isFollowing;
                      });
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            _isFollowing ? 'Following ${userName}' : 'Unfollowed ${userName}',
                          ),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _isFollowing 
                          ? Colors.grey.shade300 
                          : ColorManager.primaryColor,
                      foregroundColor: _isFollowing 
                          ? Colors.black87 
                          : Colors.white,
                      minimumSize: const Size(double.infinity, 45),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      _isFollowing ? 'Unfollow' : 'Follow',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'GillSans',
                      ),
                    ),
                  ),
                ),
              ),
            
            const SizedBox(height: 30),
            
            // Tabs: Post, Collection, Recipes
            Container(
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: Colors.grey.shade200,
                    width: 1,
                  ),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _TabButton(
                    label: 'Post',
                    isSelected: _selectedTabIndex == 0,
                    onTap: () => setState(() => _selectedTabIndex = 0),
                  ),
                  _TabButton(
                    label: 'Collection',
                    isSelected: _selectedTabIndex == 1,
                    onTap: () => setState(() => _selectedTabIndex = 1),
                  ),
                  _TabButton(
                    label: 'Recipes',
                    isSelected: _selectedTabIndex == 2,
                    onTap: () => setState(() => _selectedTabIndex = 2),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 20),
            
            // Tab Content
            _buildTabContent(),
            
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildTabContent() {
    switch (_selectedTabIndex) {
      case 0: // Post
        return _buildPostsFeed();
      case 1: // Collection
        return _buildCollectionGrid();
      case 2: // Recipes
        return _buildRecipesGrid();
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildPostsFeed() {
    // Dummy posts feed - will be replaced with real data
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 3,
      itemBuilder: (context, index) {
        return _buildPostItem(
          authorName: index == 0 ? "John Snow" : "Chef ${index + 1}",
          postTitle: index == 0 
              ? "Crunchy feta olive and spinach" 
              : "Delicious Recipe ${index + 1}",
          timeAgo: index == 0 ? "2 days ago" : "${index + 1} days ago",
          likes: index == 0 ? "1.2k" : "${(index + 1) * 100}",
        );
      },
    );
  }

  Widget _buildPostItem({
    required String authorName,
    required String postTitle,
    required String timeAgo,
    required String likes,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Author Info
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: ColorManager.primaryColor.withOpacity(0.2),
                  child: const Icon(
                    Icons.person,
                    size: 18,
                    color: ColorManager.primaryColor,
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  authorName,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'GillSans',
                  ),
                ),
                const Spacer(),
                Text(
                  timeAgo,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                    fontFamily: 'GillSans',
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 8),
          
          // Post Title
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    postTitle,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'GillSans',
                    ),
                  ),
                ),
                Row(
                  children: [
                    const Icon(Icons.favorite, size: 18, color: Colors.red),
                    const SizedBox(width: 4),
                    Text(
                      likes,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade700,
                        fontFamily: 'GillSans',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 8),
          
          // Post Image
          Container(
            height: 250,
            margin: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(12),
              image: const DecorationImage(
                image: AssetImage('assets/images/aiMeals/meal4.png'),
                fit: BoxFit.cover,
              ),
            ),
            child: Stack(
              children: [
                Positioned(
                  top: 8,
                  right: 8,
                  child: IconButton(
                    icon: const Icon(Icons.more_vert, color: Colors.white),
                    onPressed: () {},
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.black.withOpacity(0.3),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCollectionGrid() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 0.75,
        ),
        itemCount: 6,
        itemBuilder: (context, index) {
          return Container(
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: ColorManager.primaryColor.withOpacity(0.3),
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(12),
                      ),
                    ),
                    child: const Icon(
                      Icons.collections,
                      size: 40,
                      color: ColorManager.primaryColor,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text(
                    "Collection ${index + 1}",
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'GillSans',
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildRecipesGrid() {
    final int recipesCount = _displayUser?.recipesCount ?? 5;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 0.75,
        ),
        itemCount: recipesCount,
        itemBuilder: (context, index) {
          return Container(
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: ColorManager.primaryColor.withOpacity(0.3),
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(12),
                      ),
                    ),
                    child: const Icon(
                      Icons.restaurant_menu,
                      size: 40,
                      color: ColorManager.primaryColor,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text(
                    "Recipe ${index + 1}",
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'GillSans',
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String count;
  final String label;

  const _StatItem({required this.count, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          count,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            fontFamily: 'GillSans',
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            color: Colors.grey.shade600,
            fontSize: 13,
            fontFamily: 'GillSans',
          ),
        ),
      ],
    );
  }
}

class _TabButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _TabButton({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: isSelected ? ColorManager.primaryColor : Colors.transparent,
              width: 2,
            ),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 15,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            fontFamily: 'GillSans',
            color: isSelected ? Colors.black87 : Colors.grey.shade600,
          ),
        ),
      ),
    );
  }
}
