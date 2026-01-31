import 'package:fitsole_flutter/domain/blocs/blocs.dart';
import 'package:fitsole_flutter/domain/blocs/user/user_bloc.dart';
import 'package:fitsole_flutter/domain/models/response/response_user.dart';
import 'package:fitsole_flutter/presentation/components/widgets.dart';
import 'package:fitsole_flutter/presentation/helpers/helpers.dart';
import 'package:fitsole_flutter/presentation/screen/home/home.dart';
import 'package:fitsole_flutter/presentation/screen/login/login_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class LoadingPage extends StatefulWidget {
  @override
  State<LoadingPage> createState() => _LoadingPageState();
}

class _LoadingPageState extends State<LoadingPage>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 500));

    _animation =
        Tween<double>(begin: 1.0, end: 0.8).animate(_animationController);

    _animation.addStatusListener(_animationListener);

    _animationController.forward();
  }

  _animationListener(AnimationStatus status) {
    if (status == AnimationStatus.completed) {
      _animationController.reverse();
    } else if (status == AnimationStatus.dismissed) {
      _animationController.forward();
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    _animation.removeStatusListener(_animationListener);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final userBloc = BlocProvider.of<UserBloc>(context);

    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is LogOutState) {
          Navigator.of(context)
              .pushAndRemoveUntil(routeFade(page: SignInPage()), (_) => false);
        } else if (state is SuccessAuthState) {
          print('Success Auth');
          userBloc.add(OnGetUserEvent());
        }
      },
      child: BlocListener<UserBloc, UserState>(
        listener: (context, state) {
          if (state is SetUserState) {
            // Store user data globally
            GlobalUser().setUser(state.user);

            Navigator.of(context).pushAndRemoveUntil(
              routeSlide(page: HomePage()),
              (_) => false,
            );
          } else if (state is FailureUserState) {
            // Handle error if needed
          }
        },
        child: Scaffold(
          backgroundColor: Color.fromARGB(255, 255, 255, 255),
          body: Center(
              child: SizedBox(
            height: 212,
            width: 181,
            child: Column(
              children: [
                AnimatedBuilder(
                  animation: _animationController,
                  builder: (_, child) => Transform.scale(
                    scale: _animation.value,
                    child: Image.asset('assets/fraved_logo.png'),
                  ),
                ),
                AnimatedBuilder(
                    animation: _animationController,
                    builder: (_, child) => Transform.scale(
                          scale: _animation.value,
                          child: const TextFitsole(
                              text: 'Verifying user...', color: Colors.black),
                        )),
              ],
            ),
          )),
        ),
      ),
    );
  }
}

class GlobalUser {
  static final GlobalUser _instance = GlobalUser._internal();

  factory GlobalUser() {
    return _instance;
  }

  GlobalUser._internal();

  User? _user;

  User? get user => _user;

  void setUser(User user) {
    _user = user;
  }

  void clearUser() {
    _user = null;
  }
}
