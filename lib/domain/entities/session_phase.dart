/// Discrete states of a Pomodoro cycle.
enum SessionPhase {
  /// Timer is idle / waiting to start.
  idle,

  /// User is in a focus interval.
  focus,

  /// User is in a short (between-cycle) break.
  shortBreak,

  /// User is in a long break after a full set of cycles.
  longBreak;

  bool get isBreak => this == shortBreak || this == longBreak;
  bool get isFocus => this == focus;
  bool get isActive => this != idle;
}
