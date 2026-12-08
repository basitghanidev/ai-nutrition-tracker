import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../data/repositories/nutrition_repository.dart';
import '../../../../data/services/huggingface_food_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_toast.dart';

/// Profile screen matching Figma `101:475` with persistent profile editing,
/// avatar upload, calorie goal plans, and live Hugging Face token testing.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.repository, this.foodService});

  final NutritionRepository repository;
  final HuggingFaceFoodService? foodService;

  Future<void> _pickAvatar(BuildContext context) async {
    try {
      final picker = ImagePicker();
      final file = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        imageQuality: 80,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      final profile = repository.profile;
      await repository.updateProfile(
        name: profile.name,
        role: profile.role,
        dailyCalorieGoal: profile.dailyCalorieGoal,
        avatarBase64: base64Encode(bytes),
      );
    } catch (_) {}
  }

  Future<void> _openEditProfile(BuildContext context) async {
    final profile = repository.profile;
    final nameCtrl = TextEditingController(text: profile.name);
    final roleCtrl = TextEditingController(text: profile.role);
    final goalCtrl = TextEditingController(
      text: profile.dailyCalorieGoal.toString(),
    );

    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Profile'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Full Name'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: roleCtrl,
              decoration: const InputDecoration(labelText: 'Role / Bio'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: goalCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Daily Calorie Goal (kcal)',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              final goal = int.tryParse(goalCtrl.text.trim()) ?? 2000;
              await repository.updateProfile(
                name: nameCtrl.text.trim().isEmpty
                    ? profile.name
                    : nameCtrl.text.trim(),
                role: roleCtrl.text.trim().isEmpty
                    ? profile.role
                    : roleCtrl.text.trim(),
                dailyCalorieGoal: goal,
              );
              if (context.mounted) Navigator.pop(context);
            },
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primaryGreen,
            ),
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  Future<void> _openGoalPlans(BuildContext context) async {
    final plans = [
      ('Weight Loss', 'Deficit target for steady fat loss', 1600),
      ('Balanced Maintenance', 'Maintain energy & healthy weight', 2000),
      ('Active / Muscle Gain', 'High-protein surplus target', 2600),
    ];

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Nutrition Goal Plans',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            ...plans.map((p) {
              final selected = repository.profile.dailyCalorieGoal == p.$3;
              return Card(
                elevation: 0,
                color: selected
                    ? AppColors.mintSurface
                    : AppColors.creamSurface,
                margin: const EdgeInsets.only(bottom: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: ListTile(
                  title: Text(
                    p.$1,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(p.$2),
                  trailing: Text(
                    '${p.$3} kcal',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryGreenDark,
                    ),
                  ),
                  onTap: () async {
                    final current = repository.profile;
                    await repository.updateProfile(
                      name: current.name,
                      role: current.role,
                      dailyCalorieGoal: p.$3,
                    );
                    if (context.mounted) Navigator.pop(context);
                  },
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Future<void> _openAiModelSettings(BuildContext context) async {
    final geminiCtrl = TextEditingController(text: repository.geminiApiKey);
    final tokenCtrl = TextEditingController(text: repository.hfToken);
    final endpointCtrl = TextEditingController(
      text: repository.hfLocalEndpoint,
    );
    var useLocal = repository.useLocalServer;
    String? statusMsg;
    bool? statusOk;
    var testing = false;

    final testerService = foodService ?? HuggingFaceFoodService();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            24,
            20,
            24,
            MediaQuery.viewInsetsOf(context).bottom + 28,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'AI Food Recognition Settings',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 6),
              const Text(
                'Built-in Offline: Food-101 ONNX • Optional Cloud: Gemini 2.5 Flash Vision (recognizes ANY meal, rice, biryani, homemade plates + full nutrition table)',
                style: TextStyle(
                  fontSize: 12.5,
                  color: AppColors.primaryGreenDark,
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: geminiCtrl,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Gemini API Key (Recommended for ANY meal)',
                  hintText: 'AIza...',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Prefer Local Python HF Server'),
                subtitle: const Text(
                  'Use backend/hf_food_server.py running nateraw/food locally',
                ),
                value: useLocal,
                activeThumbColor: AppColors.primaryGreen,
                onChanged: (val) => setModalState(() => useLocal = val),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: endpointCtrl,
                decoration: const InputDecoration(
                  labelText: 'Local Server URL',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: tokenCtrl,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Hugging Face Inference Token',
                  hintText: 'hf_...',
                  border: OutlineInputBorder(),
                ),
              ),
              if (statusMsg != null) ...[
                const SizedBox(height: 10),
                Text(
                  statusMsg!,
                  style: TextStyle(
                    fontSize: 13,
                    color: statusOk == true
                        ? AppColors.primaryGreenDark
                        : AppColors.coral,
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: testing
                          ? null
                          : () async {
                              setModalState(() {
                                testing = true;
                                statusMsg = 'Testing connection...';
                                statusOk = null;
                              });
                              final res = await testerService.testConnection(
                                apiToken: tokenCtrl.text,
                                geminiApiKey: geminiCtrl.text,
                                localEndpoint: endpointCtrl.text,
                                useLocalServer: useLocal,
                              );
                              if (!context.mounted) return;
                              setModalState(() {
                                testing = false;
                                statusOk = res.ok;
                                statusMsg = res.message;
                              });
                            },
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 50),
                        side: const BorderSide(color: AppColors.primaryGreen),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Text(
                        testing ? 'Testing...' : 'Test Connection',
                        style: const TextStyle(
                          color: AppColors.primaryGreenDark,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: () async {
                        await repository.updateHfSettings(
                          token: tokenCtrl.text,
                          localEndpoint: endpointCtrl.text,
                          useLocalServer: useLocal,
                          geminiApiKey: geminiCtrl.text,
                        );
                        if (context.mounted) Navigator.pop(context);
                      },
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 50),
                        backgroundColor: AppColors.primaryGreen,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Text('Save Settings'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openCloudAuthSheet(BuildContext context) async {
    final emailCtrl = TextEditingController();
    final passCtrl = TextEditingController();
    var isSignUp = false;
    var busy = false;
    String? feedbackMsg;
    var feedbackOk = false;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      builder: (sheetContext) => StatefulBuilder(
        builder: (sheetContext, setModalState) => ListenableBuilder(
          listenable: repository,
          builder: (sheetContext, _) {
            return SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                24,
                20,
                24,
                MediaQuery.viewInsetsOf(sheetContext).bottom + 28,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 44,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.black12,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Supabase Cloud Sync & Account',
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.w700,
                      color: AppColors.headingDark,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    repository.isSignedIn
                        ? 'Signed in as ${repository.cloudEmail}. Meals, favorites, hydration, and calorie goals sync securely via Row-Level Security.'
                        : 'Optional: sign in to back up and sync your meals, water intake, and goals across devices. Guest mode always works locally.',
                    style: const TextStyle(
                      fontSize: 13.5,
                      height: 1.45,
                      color: AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (repository.isSignedIn) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.mintSurface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.mintBorder),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.cloud_done_rounded,
                            color: AppColors.primaryGreen,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Connected: ${repository.cloudEmail}',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primaryGreenDark,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: busy
                                ? null
                                : () async {
                                    await repository.signOutCloud();
                                    if (sheetContext.mounted) {
                                      Navigator.pop(sheetContext);
                                    }
                                    if (context.mounted) {
                                      showAppSuccessToast(
                                        context,
                                        'Signed out — Guest Mode active',
                                      );
                                    }
                                  },
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, 48),
                              side: const BorderSide(color: AppColors.coral),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            child: const Text(
                              'Sign Out',
                              style: TextStyle(color: AppColors.coral),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FilledButton(
                            onPressed: busy
                                ? null
                                : () async {
                                    setModalState(() => busy = true);
                                    final res = await repository.syncNow();
                                    if (!sheetContext.mounted) return;
                                    setModalState(() {
                                      busy = false;
                                      feedbackOk = res.ok;
                                      feedbackMsg = res.message;
                                    });
                                  },
                            style: FilledButton.styleFrom(
                              minimumSize: const Size(0, 48),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            child: Text(busy ? 'Syncing...' : 'Sync Now'),
                          ),
                        ),
                      ],
                    ),
                  ] else ...[
                    Row(
                      children: [
                        Expanded(
                          child: ChoiceChip(
                            label: const Center(child: Text('Sign In')),
                            selected: !isSignUp,
                            onSelected: (_) => setModalState(() {
                              isSignUp = false;
                              feedbackMsg = null;
                            }),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ChoiceChip(
                            label: const Center(child: Text('Create Account')),
                            selected: isSignUp,
                            onSelected: (_) => setModalState(() {
                              isSignUp = true;
                              feedbackMsg = null;
                            }),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'Email Address',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: passCtrl,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'Password (min 6 characters)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    if (feedbackMsg != null) ...[
                      const SizedBox(height: 10),
                      Text(
                        feedbackMsg!,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: feedbackOk
                              ? AppColors.primaryGreenDark
                              : AppColors.coralText,
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: FilledButton(
                        onPressed: busy
                            ? null
                            : () async {
                                final email = emailCtrl.text.trim();
                                final pass = passCtrl.text;
                                if (!email.contains('@') || pass.length < 6) {
                                  setModalState(() {
                                    feedbackOk = false;
                                    feedbackMsg =
                                        'Enter a valid email and a password of 6+ characters.';
                                  });
                                  return;
                                }
                                setModalState(() {
                                  busy = true;
                                  feedbackMsg = null;
                                });
                                if (isSignUp) {
                                  final res = await repository.signUpWithEmail(
                                    email,
                                    pass,
                                  );
                                  if (!sheetContext.mounted) return;
                                  setModalState(() {
                                    busy = false;
                                    feedbackOk = res.ok;
                                    feedbackMsg = res.message;
                                  });
                                  if (res.ok && !res.needsEmailConfirmation) {
                                    Navigator.pop(sheetContext);
                                    if (context.mounted) {
                                      showAppSuccessToast(
                                        context,
                                        'Account synced with Supabase!',
                                      );
                                    }
                                  }
                                } else {
                                  final res = await repository.signInWithEmail(
                                    email,
                                    pass,
                                  );
                                  if (!sheetContext.mounted) return;
                                  setModalState(() {
                                    busy = false;
                                    feedbackOk = res.ok;
                                    feedbackMsg = res.message;
                                  });
                                  if (res.ok) {
                                    Navigator.pop(sheetContext);
                                    if (context.mounted) {
                                      showAppSuccessToast(
                                        context,
                                        'Signed in & synced!',
                                      );
                                    }
                                  }
                                }
                              },
                        style: FilledButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: Text(
                          busy
                              ? 'Connecting...'
                              : isSignUp
                              ? 'Create Account'
                              : 'Sign In & Sync',
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  void _showSimpleInfo(BuildContext context, String title, String message) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _openAboutAppSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      builder: (sheetContext) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 18, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.black12,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'About kcal Nutrition',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: AppColors.headingDark,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'AI-powered nutrition tracker designed for instant calorie logging, Nutrition Facts analysis, and daily hydration tracking.',
              style: TextStyle(
                fontSize: 14,
                height: 1.45,
                color: AppColors.textMuted,
              ),
            ),
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.mintSurface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.mintBorder),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.verified_user_outlined,
                    color: AppColors.primaryGreen,
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Works out of the box with ZERO API keys: uses On-Device Food-101 ONNX AI, Reference Meal Samples, and OpenFoodFacts.',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primaryGreenDark,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'App Design System & Theme',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.headingDark,
              ),
            ),
            const SizedBox(height: 8),
            const Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _ThemeSwatchChip(
                  color: AppColors.primaryGreen,
                  label: 'Forest Green #1F7A3E',
                ),
                _ThemeSwatchChip(
                  color: AppColors.coral,
                  label: 'Terracotta #E85A47',
                ),
                _ThemeSwatchChip(
                  color: AppColors.lavender,
                  label: 'Indigo #5D579E',
                ),
                _ThemeSwatchChip(
                  color: AppColors.creamSurface,
                  label: 'Cream #FAF3E8',
                ),
              ],
            ),
            const SizedBox(height: 10),
            const Text(
              'Typography: Signika (UI & headings) + Nunito (wordmark)',
              style: TextStyle(fontSize: 12.5, color: AppColors.textMuted),
            ),
            const SizedBox(height: 8),
            const Text(
              'UI Credit: Based on the free "Nutrition App UI" kit from Figma Community, extended with custom AI scanning, Nutrition Facts Table, and 7-day diary.',
              style: TextStyle(fontSize: 12, color: AppColors.textMuted),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: FilledButton(
                onPressed: () => Navigator.pop(sheetContext),
                child: const Text('Got It'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: repository,
      builder: (context, _) {
        final user = repository.profile;

        return SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 24),
            child: Column(
              children: [
                const SizedBox(height: 18),
                const Text(
                  'Profile',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.6,
                    color: AppColors.headingDark,
                  ),
                ),
                const SizedBox(height: 36),
                GestureDetector(
                  onTap: () => _pickAvatar(context),
                  child: Stack(
                    children: [
                      ClipOval(
                        child: user.avatarBase64 != null
                            ? Image.memory(
                                base64Decode(user.avatarBase64!),
                                width: 160,
                                height: 160,
                                fit: BoxFit.cover,
                              )
                            : Image.asset(
                                user.avatarAsset,
                                width: 160,
                                height: 160,
                                fit: BoxFit.cover,
                              ),
                      ),
                      Positioned(
                        right: 12,
                        bottom: 4,
                        child: Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color: AppColors.coral,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                          alignment: Alignment.center,
                          child: SvgPicture.asset(
                            'assets/icons/profile_crown.svg',
                            width: 12,
                            height: 8,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  user.name,
                  style: const TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.w400,
                    letterSpacing: 1.25,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  user.role,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w400,
                    letterSpacing: 0.8,
                    color: Color(0xFFA1A1A1),
                  ),
                ),
                const SizedBox(height: 10),
                InkWell(
                  onTap: () => _openCloudAuthSheet(context),
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: repository.isSignedIn
                          ? AppColors.mintSurface
                          : AppColors.creamSurface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: repository.isSignedIn
                            ? AppColors.mintBorder
                            : AppColors.creamBorder,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          repository.isSignedIn
                              ? Icons.cloud_done_rounded
                              : Icons.cloud_outlined,
                          size: 15,
                          color: repository.isSignedIn
                              ? AppColors.primaryGreen
                              : AppColors.textMuted,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          repository.isSignedIn
                              ? 'Cloud Sync: ${repository.cloudEmail}'
                              : 'Guest Mode • Tap for Cloud Sync',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: repository.isSignedIn
                                ? AppColors.primaryGreenDark
                                : AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                _ProfileMenuRow(
                  iconAsset: 'assets/icons/menu_profile.svg',
                  title: 'Edit Profile',
                  onTap: () => _openEditProfile(context),
                ),
                _ProfileMenuRow(
                  iconAsset: 'assets/icons/menu_paper.svg',
                  title: 'Cloud Account & Sync',
                  onTap: () => _openCloudAuthSheet(context),
                ),
                _ProfileMenuRow(
                  iconAsset: 'assets/icons/menu_paper.svg',
                  title: 'Daily Calories & Meal History',
                  onTap: () => context.push('/history'),
                ),
                _ProfileMenuRow(
                  iconAsset: 'assets/icons/menu_star.svg',
                  title: 'Renew Plans',
                  onTap: () => _openGoalPlans(context),
                ),
                _ProfileMenuRow(
                  iconAsset: 'assets/icons/menu_setting.svg',
                  title: 'Settings',
                  onTap: () => _openAiModelSettings(context),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 32, vertical: 8),
                  child: Divider(height: 1, color: AppColors.divider),
                ),
                _ProfileMenuRow(
                  iconAsset: 'assets/icons/menu_paper.svg',
                  title: 'About App & Theme',
                  onTap: () => _openAboutAppSheet(context),
                ),
                _ProfileMenuRow(
                  iconAsset: 'assets/icons/menu_paper.svg',
                  title: 'Terms & Privacy Policy',
                  onTap: () => _showSimpleInfo(
                    context,
                    'Terms & Privacy Policy',
                    'Food photos are analyzed offline on-device via Lumia101/Food101-EfficientNet-B0 (ONNX) with optional Gemini 2.5 Flash Vision or Hugging Face nateraw/food. Live food searches use OpenFoodFacts.',
                  ),
                ),
                _ProfileMenuRow(
                  iconAsset: 'assets/icons/menu_logout.svg',
                  title: 'Log Out',
                  onTap: () async {
                    if (repository.isSignedIn) {
                      await repository.signOutCloud();
                    }
                    await repository.resetOnboarding();
                    if (context.mounted) context.go('/onboarding');
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ProfileMenuRow extends StatelessWidget {
  const _ProfileMenuRow({
    required this.iconAsset,
    required this.title,
    required this.onTap,
  });

  final String iconAsset;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 6),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.divider, width: 1.2),
            boxShadow: AppShadows.subtle,
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.creamSurface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.creamBorder),
                ),
                alignment: Alignment.center,
                child: SvgPicture.asset(iconAsset, width: 26, height: 26),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.2,
                    color: AppColors.textBody,
                  ),
                ),
              ),
              SvgPicture.asset(
                'assets/icons/icon_arrow_right_light.svg',
                width: 22,
                height: 22,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ThemeSwatchChip extends StatelessWidget {
  const _ThemeSwatchChip({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 14,
            height: 14,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.divider),
            ),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.textBody,
            ),
          ),
        ],
      ),
    );
  }
}
