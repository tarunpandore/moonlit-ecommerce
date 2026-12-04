import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../models/user_profile.dart';
import '../../repositories/auth_repository.dart';

sealed class AuthEvent extends Equatable {
  const AuthEvent();
  @override
  List<Object?> get props => [];
}

class AuthStarted extends AuthEvent {}

class AuthSignInRequested extends AuthEvent {
  const AuthSignInRequested(this.email, this.password);
  final String email;
  final String password;
  @override
  List<Object?> get props => [email, password];
}

class AuthSignUpRequested extends AuthEvent {
  const AuthSignUpRequested({
    required this.email,
    required this.password,
    this.username,
  });
  final String email;
  final String password;
  final String? username;
  @override
  List<Object?> get props => [email, password, username];
}

class AuthPasswordResetRequested extends AuthEvent {
  const AuthPasswordResetRequested(this.email);
  final String email;
  @override
  List<Object?> get props => [email];
}

class AuthProfileUpdated extends AuthEvent {
  const AuthProfileUpdated({this.username, this.phoneNumber});
  final String? username;
  final String? phoneNumber;
  @override
  List<Object?> get props => [username, phoneNumber];
}

class AuthAddressAdded extends AuthEvent {
  const AuthAddressAdded({
    required this.label,
    required this.line1,
    required this.city,
    required this.state,
    required this.postalCode,
  });
  final String label;
  final String line1;
  final String city;
  final String state;
  final String postalCode;
  @override
  List<Object?> get props => [label, line1, city, state, postalCode];
}

class AuthSignOutRequested extends AuthEvent {}

class AuthGoogleSignInRequested extends AuthEvent {}

sealed class AuthState extends Equatable {
  const AuthState();
  @override
  List<Object?> get props => [];
}

class AuthUnknown extends AuthState {}

class AuthLoading extends AuthState {}

class AuthAuthenticated extends AuthState {
  const AuthAuthenticated({
    required this.profile,
    this.addresses = const [],
  });

  final UserProfile profile;
  final List<AddressModel> addresses;

  AddressModel? get defaultAddress {
    if (addresses.isEmpty) return null;
    return addresses.firstWhere(
      (a) => a.isDefault,
      orElse: () => addresses.first,
    );
  }

  @override
  List<Object?> get props => [profile, addresses];
}

class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated([this.message]);
  final String? message;
  @override
  List<Object?> get props => [message];
}

String _extractError(Object e) {
  if (e is DioException) {
    final data = e.response?.data;
    if (data is Map && data['error'] != null) {
      return data['error'].toString();
    }
    if (e.type == DioExceptionType.connectionError ||
        e.type == DioExceptionType.connectionTimeout) {
      return 'Could not reach MoonLit servers. Check your internet connection.';
    }
  }
  return 'Something went wrong. Please try again.';
}

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({AuthRepository? repo})
      : _repo = repo ?? AuthRepository(),
        super(AuthUnknown()) {
    on<AuthStarted>(_onStarted);
    on<AuthSignInRequested>(_onSignIn);
    on<AuthGoogleSignInRequested>(_onGoogleSignIn);
    on<AuthSignUpRequested>(_onSignUp);
    on<AuthPasswordResetRequested>(_onPasswordReset);
    on<AuthProfileUpdated>(_onProfileUpdated);
    on<AuthAddressAdded>(_onAddressAdded);
    on<AuthSignOutRequested>(_onSignOut);
  }

  final AuthRepository _repo;

  Future<void> _onStarted(AuthStarted event, Emitter<AuthState> emit) async {
    final restored = await _repo.restoreSession();
    if (restored != null) {
      emit(AuthAuthenticated(
        profile: restored.profile,
        addresses: restored.addresses,
      ));
    } else {
      emit(const AuthUnauthenticated());
    }
  }

  Future<void> _onSignIn(AuthSignInRequested event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      final session = await _repo.signIn(event.email, event.password);
      emit(AuthAuthenticated(
        profile: session.profile,
        addresses: session.addresses,
      ));
    } catch (e) {
      emit(AuthUnauthenticated(_extractError(e)));
    }
  }

  Future<void> _onGoogleSignIn(
    AuthGoogleSignInRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    try {
      final session = await _repo.signInWithGoogle();
      if (session == null) {
        emit(const AuthUnauthenticated());
        return;
      }
      emit(AuthAuthenticated(
        profile: session.profile,
        addresses: session.addresses,
      ));
    } catch (e) {
      emit(AuthUnauthenticated(_extractError(e)));
    }
  }

  Future<void> _onSignUp(AuthSignUpRequested event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      final session = await _repo.signUp(
        email: event.email,
        password: event.password,
        username: event.username,
      );
      if (session != null) {
        emit(AuthAuthenticated(
          profile: session.profile,
          addresses: session.addresses,
        ));
      } else {
        emit(const AuthUnauthenticated(
          'Account created. Check your email to confirm, then sign in.',
        ));
      }
    } catch (e) {
      emit(AuthUnauthenticated(_extractError(e)));
    }
  }

  Future<void> _onPasswordReset(
    AuthPasswordResetRequested event,
    Emitter<AuthState> emit,
  ) async {
    try {
      await _repo.sendPasswordReset(event.email);
      emit(const AuthUnauthenticated('Password reset email sent.'));
    } catch (e) {
      emit(AuthUnauthenticated(_extractError(e)));
    }
  }

  Future<void> _onProfileUpdated(
    AuthProfileUpdated event,
    Emitter<AuthState> emit,
  ) async {
    final curr = state;
    if (curr is! AuthAuthenticated) return;
    final updated = await _repo.updateProfile(
      username: event.username,
      phoneNumber: event.phoneNumber,
    );
    emit(AuthAuthenticated(profile: updated, addresses: curr.addresses));
  }

  Future<void> _onAddressAdded(
    AuthAddressAdded event,
    Emitter<AuthState> emit,
  ) async {
    final curr = state;
    if (curr is! AuthAuthenticated) return;
    final added = await _repo.addAddress(
      label: event.label,
      line1: event.line1,
      city: event.city,
      state: event.state,
      postalCode: event.postalCode,
    );
    emit(AuthAuthenticated(
      profile: curr.profile,
      addresses: [added, ...curr.addresses],
    ));
  }

  Future<void> _onSignOut(AuthSignOutRequested event, Emitter<AuthState> emit) async {
    await _repo.signOut();
    emit(const AuthUnauthenticated());
  }
}
