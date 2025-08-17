import 'package:article_generator/firebase_options.dart';
import 'package:firebase_ai/firebase_ai.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Initialize the Gemini Developer API backend service
  // Create a `GenerativeModel` instance with a model that supports your use case

  runApp(MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: ArticleGeneratorScreen(),
      // Scaffold(
      //   body: SafeArea(
      //     child: Padding(
      //       padding: const EdgeInsets.all(16.0),
      //       child: SingleChildScrollView(
      //         child: Text(
      //           response.text ?? 'Our AI returned an empty response!',
      //         ),
      //       ),
      //     ),
      //   ),
      // ),
    );
  }
}

class ArticleGeneratorScreen extends StatefulWidget {
  const ArticleGeneratorScreen({super.key});

  @override
  State<ArticleGeneratorScreen> createState() => _ArticleGeneratorScreenState();
}

class _ArticleGeneratorScreenState extends State<ArticleGeneratorScreen>
    with TickerProviderStateMixin {
  final TextEditingController _keywordController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  late AnimationController _animationController;
  late AnimationController _listAnimationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  bool _isLoading = false;
  bool _hasSearched = false;
  List<ArticleIdea> _articleIdeas = [];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _listAnimationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _animationController,
            curve: Curves.easeOutCubic,
          ),
        );

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _listAnimationController.dispose();
    _keywordController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _generateArticleIdeas() async {
    if (_keywordController.text.trim().isEmpty) return;

    setState(() {
      _isLoading = true;
      _hasSearched = false;
    });
    final model = FirebaseAI.googleAI().generativeModel(
      model: 'gemini-2.5-flash',
    );

    // Provide a prompt that contains text
    final prompt = [
      Content.text('''
Generate five distinct and high-quality article ideas based on the following user-provided keyword or phrase. The ideas should be creative, engaging, and suitable for a broad audience. Each idea must be a compelling headline or a concise, descriptive title. The output should be a single, comma-separated list of these five article ideas. Do not include any additional text, numbering, or formatting.
For example, if the input is 'sustainable living', the output should be in the format:
The Future of Urban Farming: Greening Our Cities, 5 Simple Swaps for a More Eco-Friendly Kitchen, Beyond Recycling: The Power of a Circular Economy, How to Build a Capsule Wardrobe and Reduce Fashion Waste, The Rise of Zero-Waste Travel: Exploring the World Sustainably

keyword = ${_keywordController.text}
'''),
    ];
    final response = await model.generateContent(prompt);

    // Simulate API call
    // await Future.delayed(const Duration(milliseconds: 1500));

    final keyword = _keywordController.text.trim();
    final splittedArticleIdeas = response.text?.split(',').toList() ?? [];
    final ideas = splittedArticleIdeas
        .map(
          (articleIdea) => ArticleIdea(
            title: articleIdea,
            description:
                "A comprehensive overview covering everything you need to know about $keyword, including best practices and latest trends.",
            category: "Guide",
            readTime: "8 min read",
            difficulty: "Beginner",
          ),
        )
        .toList();

    setState(() {
      _isLoading = false;
      _hasSearched = true;
      _articleIdeas = ideas;
    });

    _listAnimationController.forward();
  }

  List<ArticleIdea> _generateMockIdeas(String keyword) {
    return [
      ArticleIdea(
        title: "The Ultimate Guide to $keyword in 2024",
        description:
            "A comprehensive overview covering everything you need to know about $keyword, including best practices and latest trends.",
        category: "Guide",
        readTime: "8 min read",
        difficulty: "Beginner",
      ),
      ArticleIdea(
        title: "10 Common $keyword Mistakes to Avoid",
        description:
            "Learn from others' experiences and avoid these frequent pitfalls when working with $keyword.",
        category: "Tips",
        readTime: "5 min read",
        difficulty: "Intermediate",
      ),
      ArticleIdea(
        title: "How $keyword is Revolutionizing the Industry",
        description:
            "Explore the transformative impact of $keyword and what it means for the future of the industry.",
        category: "Analysis",
        readTime: "12 min read",
        difficulty: "Advanced",
      ),
      ArticleIdea(
        title: "$keyword: From Beginner to Expert",
        description:
            "A step-by-step roadmap to master $keyword, with practical examples and real-world applications.",
        category: "Tutorial",
        readTime: "15 min read",
        difficulty: "All Levels",
      ),
      ArticleIdea(
        title: "Case Study: Successful $keyword Implementation",
        description:
            "Real-world examples of how companies have successfully leveraged $keyword to achieve their goals.",
        category: "Case Study",
        readTime: "10 min read",
        difficulty: "Intermediate",
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [colorScheme.surface, colorScheme.surface.withOpacity(0.8)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(24.0),
                child: AnimatedBuilder(
                  animation: _fadeAnimation,
                  builder: (context, child) {
                    return Opacity(
                      opacity: _fadeAnimation.value,
                      child: SlideTransition(
                        position: _slideAnimation,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Article Idea',
                              style: theme.textTheme.headlineLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: colorScheme.onSurface,
                              ),
                            ),
                            Text(
                              'Generator',
                              style: theme.textTheme.headlineLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: colorScheme.primary,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Enter a keyword to generate compelling article ideas',
                              style: theme.textTheme.bodyLarge?.copyWith(
                                color: colorScheme.onSurface.withOpacity(0.7),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              // Search Section
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: AnimatedBuilder(
                  animation: _fadeAnimation,
                  builder: (context, child) {
                    return Opacity(
                      opacity: _fadeAnimation.value,
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: colorScheme.shadow.withOpacity(0.1),
                              blurRadius: 20,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: TextField(
                          controller: _keywordController,
                          focusNode: _focusNode,
                          onSubmitted: (_) => _generateArticleIdeas(),
                          decoration: InputDecoration(
                            hintText:
                                'Enter a keyword (e.g., "AI", "Flutter", "Marketing")',
                            hintStyle: TextStyle(
                              color: colorScheme.onSurface.withOpacity(0.5),
                            ),
                            prefixIcon: Icon(
                              Icons.search_rounded,
                              color: colorScheme.primary,
                            ),
                            suffixIcon: _isLoading
                                ? Container(
                                    width: 20,
                                    height: 20,
                                    margin: const EdgeInsets.all(12),
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: colorScheme.primary,
                                    ),
                                  )
                                : IconButton(
                                    onPressed: _generateArticleIdeas,
                                    icon: Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: colorScheme.primary,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Icon(
                                        Icons.auto_awesome_rounded,
                                        color: colorScheme.onPrimary,
                                        size: 20,
                                      ),
                                    ),
                                  ),
                            filled: true,
                            fillColor: colorScheme.surface,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide(
                                color: colorScheme.outline.withOpacity(0.2),
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide(
                                color: colorScheme.outline.withOpacity(0.2),
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide(
                                color: colorScheme.primary,
                                width: 2,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 24),

              // Results Section
              Expanded(child: _buildResultsSection(theme, colorScheme)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResultsSection(ThemeData theme, ColorScheme colorScheme) {
    if (!_hasSearched && !_isLoading) {
      return Center(
        child: AnimatedBuilder(
          animation: _fadeAnimation,
          builder: (context, child) {
            return Opacity(
              opacity: _fadeAnimation.value * 0.7,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.lightbulb_outline_rounded,
                    size: 80,
                    color: colorScheme.primary.withOpacity(0.3),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Enter a keyword to get started',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: colorScheme.onSurface.withOpacity(0.5),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      );
    }

    if (_isLoading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: colorScheme.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(30),
              ),
              child: Center(
                child: CircularProgressIndicator(
                  color: colorScheme.primary,
                  strokeWidth: 3,
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Generating article ideas...',
              style: theme.textTheme.titleMedium?.copyWith(
                color: colorScheme.onSurface.withOpacity(0.7),
              ),
            ),
          ],
        ),
      );
    }

    return AnimatedBuilder(
      animation: _listAnimationController,
      builder: (context, child) {
        return ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          itemCount: _articleIdeas.length,
          itemBuilder: (context, index) {
            final delay = index * 0.1;
            final animation = Tween<double>(begin: 0.0, end: 1.0).animate(
              CurvedAnimation(
                parent: _listAnimationController,
                curve: Interval(delay, 1.0, curve: Curves.easeOutCubic),
              ),
            );

            return AnimatedBuilder(
              animation: animation,
              builder: (context, child) {
                return Transform.translate(
                  offset: Offset(0, 30 * (1 - animation.value)),
                  child: Opacity(
                    opacity: animation.value,
                    child: ArticleIdeaCard(
                      idea: _articleIdeas[index],
                      colorScheme: colorScheme,
                      theme: theme,
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}

class ArticleIdea {
  final String title;
  final String description;
  final String category;
  final String readTime;
  final String difficulty;

  ArticleIdea({
    required this.title,
    required this.description,
    required this.category,
    required this.readTime,
    required this.difficulty,
  });
}

class ArticleIdeaCard extends StatelessWidget {
  final ArticleIdea idea;
  final ColorScheme colorScheme;
  final ThemeData theme;

  const ArticleIdeaCard({
    super.key,
    required this.idea,
    required this.colorScheme,
    required this.theme,
  });

  Color _getDifficultyColor() {
    switch (idea.difficulty.toLowerCase()) {
      case 'beginner':
        return Colors.green;
      case 'intermediate':
        return Colors.orange;
      case 'advanced':
        return Colors.red;
      default:
        return colorScheme.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colorScheme.outline.withOpacity(0.1)),
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            // Handle tap
          },
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header row with category and difficulty
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: colorScheme.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        idea.category,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: _getDifficultyColor().withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        idea.difficulty,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: _getDifficultyColor(),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Title
                Text(
                  idea.title,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: colorScheme.onSurface,
                  ),
                ),

                const SizedBox(height: 8),

                // Description
                Text(
                  idea.description,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurface.withOpacity(0.7),
                    height: 1.5,
                  ),
                ),

                const SizedBox(height: 16),

                // Footer with read time and action
                Row(
                  children: [
                    Icon(
                      Icons.access_time_rounded,
                      size: 16,
                      color: colorScheme.onSurface.withOpacity(0.5),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      idea.readTime,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: colorScheme.onSurface.withOpacity(0.5),
                      ),
                    ),
                    const Spacer(),
                    Icon(
                      Icons.arrow_forward_rounded,
                      size: 20,
                      color: colorScheme.primary,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
