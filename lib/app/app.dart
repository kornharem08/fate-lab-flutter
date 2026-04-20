import 'dart:async';

import 'package:flutter/material.dart';
import 'package:modern_divination_hub/app/theme/app_theme.dart';
import 'package:modern_divination_hub/features/home/data/repositories/home_content_repository.dart';
import 'package:modern_divination_hub/features/home/data/services/home_content_service.dart';
import 'package:modern_divination_hub/features/home/data/services/user_profile_service.dart';
import 'package:modern_divination_hub/features/home/domain/models/bazi_profile.dart';
import 'package:modern_divination_hub/features/home/domain/models/user_profile_upsert.dart';
import 'package:modern_divination_hub/features/home/presentation/screens/home_screen.dart';
import 'package:modern_divination_hub/features/home/presentation/viewmodels/home_view_model.dart';
import 'package:modern_divination_hub/features/sign_in/presentation/screens/sign_in_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class DivinationHubApp extends StatefulWidget {
  const DivinationHubApp({
    super.key,
    this.supabaseClient,
    this.supabaseRedirectUrl = '',
    this.userProfileService,
  });

  final SupabaseClient? supabaseClient;
  final String supabaseRedirectUrl;
  final UserProfileService? userProfileService;

  @override
  State<DivinationHubApp> createState() => _DivinationHubAppState();
}

class _DivinationHubAppState extends State<DivinationHubApp> {
  static const _longdoApiKey = '6bbbc5d9eacb18a72660fbfbc16d3b57';

  late final HomeContentRepository _homeRepository;
  late final UserProfileService _userProfileService;
  late final HomeViewModel _homeViewModel;
  StreamSubscription<AuthState>? _authSubscription;
  bool _isAuthenticated = false;
  bool _isSigningIn = false;
  String? _signInError;
  String? _lastSyncedAuthUserId;

  String get _displayName {
    final user = widget.supabaseClient?.auth.currentUser;
    final metaName = user?.userMetadata?['full_name'] as String?;
    final fallbackName = user?.email?.split('@').first;
    return metaName?.trim().isNotEmpty == true
        ? metaName!.trim()
        : (fallbackName?.trim().isNotEmpty == true
              ? fallbackName!.trim()
              : 'สมชาย มั่งคั่ง');
  }

  String get _email {
    final userEmail = widget.supabaseClient?.auth.currentUser?.email;
    return userEmail?.trim().isNotEmpty == true
        ? userEmail!.trim()
        : 'somchai@example.com';
  }

  @override
  void initState() {
    super.initState();
    final service = HomeContentService(longdoApiKey: _longdoApiKey);
    _homeRepository = HomeContentRepository(service: service);
    _userProfileService = widget.userProfileService ?? UserProfileService();
    _homeViewModel = HomeViewModel(repository: _homeRepository)..load();

    final authClient = widget.supabaseClient;
    if (authClient != null) {
      _isAuthenticated = authClient.auth.currentSession != null;
      _authSubscription = authClient.auth.onAuthStateChange.listen((event) {
        final session = event.session;
        if (!mounted) {
          return;
        }
        setState(() {
          _isAuthenticated = session != null;
          _isSigningIn = false;
          _signInError = null;
        });

        if (event.event == AuthChangeEvent.signedIn && session != null) {
          unawaited(_syncSignedInUserProfile());
        }

        if (event.event == AuthChangeEvent.signedOut) {
          _lastSyncedAuthUserId = null;
        }
      });
    }
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    _homeViewModel.dispose();
    super.dispose();
  }

  Future<void> _handleGoogleSignIn() async {
    final authClient = widget.supabaseClient;

    if (authClient == null) {
      setState(() {
        _isAuthenticated = true;
      });
      return;
    }

    setState(() {
      _isSigningIn = true;
      _signInError = null;
    });

    try {
      await authClient.auth.signInWithOAuth(
        OAuthProvider.google,
        redirectTo: widget.supabaseRedirectUrl.isEmpty
            ? null
            : widget.supabaseRedirectUrl,
      );
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _isSigningIn = false;
        _signInError = error.toString();
      });
    }
  }

  Future<void> _syncSignedInUserProfile() async {
    final authClient = widget.supabaseClient;
    final user = authClient?.auth.currentUser;
    if (user == null) {
      return;
    }

    if (_lastSyncedAuthUserId == user.id) {
      return;
    }

    final payload = _buildUserProfileUpsert(
      user: user,
      baziProfile: _homeRepository.cachedBaziProfile,
    );

    try {
      await _userProfileService.upsertUserProfile(payload);
      _lastSyncedAuthUserId = user.id;
    } catch (error) {
      debugPrint('User profile sync failed: $error');
    }
  }

  UserProfileUpsert _buildUserProfileUpsert({
    required User user,
    required BaziProfile? baziProfile,
  }) {
    final metadata = user.userMetadata ?? const <String, dynamic>{};
    UserIdentity? googleIdentity;
    for (final identity in user.identities ?? const <UserIdentity>[]) {
      if (identity.provider == 'google') {
        googleIdentity = identity;
        break;
      }
    }
    final identityData = googleIdentity?.identityData ?? const <String, dynamic>{};

    final googleId = _readString(identityData['sub']) ??
        _readString(identityData['id']) ??
        _readString(googleIdentity?.identityId) ??
        user.id;
    final email = _readString(user.email) ??
        _readString(metadata['email']) ??
        'unknown@example.com';
    final displayName = _readString(metadata['full_name']) ??
        _readString(metadata['name']) ??
        _readString(identityData['full_name']) ??
        _readString(identityData['name']) ??
        email.split('@').first;
    final imageUrls = <String>{
      if (_readString(metadata['avatar_url']) case final avatarUrl?) avatarUrl,
      if (_readString(metadata['picture']) case final pictureUrl?) pictureUrl,
      if (_readString(identityData['avatar_url']) case final identityAvatar?)
        identityAvatar,
      if (_readString(identityData['picture']) case final identityPicture?)
        identityPicture,
    }.toList(growable: false);

    return UserProfileUpsert(
      googleId: googleId,
      email: email,
      displayName: displayName,
      birthDate: baziProfile == null ? null : _formatBirthDate(baziProfile.birthDate),
      birthTime: baziProfile == null ? null : _formatBirthTime(baziProfile.birthTime),
      lat: baziProfile?.latitude,
      lng: baziProfile?.longitude,
      address: baziProfile?.birthPlace,
      imageUrls: imageUrls,
    );
  }

  String? _readString(Object? value) {
    if (value is! String) {
      return null;
    }

    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  String _formatBirthDate(DateTime birthDate) {
    final year = birthDate.year.toString().padLeft(4, '0');
    final month = birthDate.month.toString().padLeft(2, '0');
    final day = birthDate.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  String _formatBirthTime(TimeOfDayValue birthTime) {
    final hour = birthTime.hour.toString().padLeft(2, '0');
    final minute = birthTime.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  Future<void> _handleSignOut() async {
    final authClient = widget.supabaseClient;
    if (authClient == null) {
      setState(() {
        _isAuthenticated = false;
      });
      return;
    }

    await authClient.auth.signOut();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Modern Divination Hub',
      theme: AppTheme.light(),
      home: _isAuthenticated
          ? HomeScreen(
              viewModel: _homeViewModel,
              displayName: _displayName,
              email: _email,
              onSignOutRequested: _handleSignOut,
            )
          : SignInScreen(
              onGoogleSignInPressed: _handleGoogleSignIn,
              isLoading: _isSigningIn,
              errorMessage: _signInError,
            ),
    );
  }
}