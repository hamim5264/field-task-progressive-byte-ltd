abstract class AuthEvent {
  const AuthEvent();
}

class CheckAuthStatusEvent extends AuthEvent {}

class LoginSubmittedEvent extends AuthEvent {
  final String email;
  final String password;

  const LoginSubmittedEvent({required this.email, required this.password});
}

class RegisterSubmittedEvent extends AuthEvent {
  final String email;
  final String password;
  final String fullName;

  const RegisterSubmittedEvent({
    required this.email,
    required this.password,
    required this.fullName,
  });
}

class LogoutRequestedEvent extends AuthEvent {}
