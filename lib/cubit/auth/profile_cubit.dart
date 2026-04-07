import 'package:bloc/bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

// Состояния
abstract class ProfileState {}
class ProfileInitial extends ProfileState {}
class ProfileLoading extends ProfileState {}
class ProfileLoaded extends ProfileState {
  final String email;
  final String? name;
  ProfileLoaded(this.email, this.name);
}
class ProfileError extends ProfileState {
  final String message;
  ProfileError(this.message);
}
class ProfilePasswordChanged extends ProfileState {}

class ProfileCubit extends Cubit<ProfileState> {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  ProfileCubit() : super(ProfileInitial());

  Future<void> loadUserProfile() async {
    final user = _auth.currentUser;
    if (user != null) {
      emit(ProfileLoaded(user.email ?? 'Email не указан', user.displayName));
    } else {
      emit(ProfileError("Пользователь не авторизован"));
    }
  }

  Future<void> changePassword({
    required String oldPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    final currentUser = _auth.currentUser;
    final String currentEmail = currentUser?.email ?? '';
    final String? currentName = currentUser?.displayName;

    // 1. Локальные валидации
    if (oldPassword.isEmpty || newPassword.isEmpty || confirmPassword.isEmpty) {
      emit(ProfileError("Заполните все поля"));
      emit(ProfileLoaded(currentEmail, currentName));
      return;
    }

    if (newPassword.length < 6) {
      emit(ProfileError("Новый пароль должен быть не менее 6 символов"));
      emit(ProfileLoaded(currentEmail, currentName));
      return;
    }

    // ПРОВЕРКА НА СПЕЦСИМВОЛ
    // Регулярное выражение ищет хотя бы один символ, который не является буквой или цифрой
    final specialCharRegExp = RegExp(r'[!@#$%^&*(),.?":{}|<>]');
    if (!specialCharRegExp.hasMatch(newPassword)) {
      emit(ProfileError("Пароль должен содержать хотя бы один спецсимвол (!@#\$%^&*)"));
      emit(ProfileLoaded(currentEmail, currentName));
      return;
    }

    if (newPassword != confirmPassword) {
      emit(ProfileError("Новые пароли не совпадают"));
      emit(ProfileLoaded(currentEmail, currentName));
      return;
    }

    if (oldPassword == newPassword) {
      emit(ProfileError("Новый пароль не может совпадать со старым"));
      emit(ProfileLoaded(currentEmail, currentName));
      return;
    }

    emit(ProfileLoading());

    try {
      if (currentUser != null && currentUser.email != null) {
        // 2. Реаутентификация
        AuthCredential credential = EmailAuthProvider.credential(
          email: currentUser.email!,
          password: oldPassword,
        );

        // Попытка подтвердить личность
        await currentUser.reauthenticateWithCredential(credential);
        
        // 3. Обновление пароля
        await currentUser.updatePassword(newPassword);
        
        emit(ProfilePasswordChanged());
        emit(ProfileLoaded(currentEmail, currentName));
      }
    } on FirebaseAuthException catch (e) {
      String errorMessage = "Произошла ошибка";
      
      // Расширенная обработка ошибок
      switch (e.code) {
        case 'wrong-password':
        case 'invalid-credential': // Добавлено для новых версий Firebase
          errorMessage = "Неверный старый пароль";
          break;
        case 'weak-password':
          errorMessage = "Слишком слабый новый пароль";
          break;
        case 'user-token-expired':
        case 'network-request-failed':
          errorMessage = "Ошибка сети. Проверьте соединение";
          break;
        case 'too-many-requests':
          errorMessage = "Слишком много попыток. Попробуйте позже";
          break;
        default:
          errorMessage = e.message ?? "Ошибка авторизации";
      }
      
      emit(ProfileError(errorMessage));
      emit(ProfileLoaded(currentEmail, currentName));
    } catch (e) {
      emit(ProfileError("Непредвиденная ошибка: $e"));
      emit(ProfileLoaded(currentEmail, currentName));
    }
  }
}