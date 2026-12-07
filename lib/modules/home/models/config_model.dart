import 'package:get/get.dart';
import 'package:oasx/modules/home/models/taskitem_model.dart';

enum ScriptState {
  inactive,
  running,
  warning,
  updating,
  ;

  static ScriptState getState(dynamic value) {
    return switch (value) {
      0 => inactive,
      1 => running,
      2 => warning,
      3 => updating,
      _ => inactive,
    };
  }
}

class ScriptModel {
  String name;
  final state = ScriptState.updating.obs;
  final runningTask = TaskItemModel('', '', '').obs;
  final pendingTaskList = <TaskItemModel>[].obs;
  final waitingTaskList = <TaskItemModel>[].obs;

  /// 是否允许截图（模拟器实例运行中为 false，桌面客户端模式恒为 true）。
  ///
  /// 由后端随 ws 状态下发，前端据此置灰截图按钮。
  final screenshotAllowed = true.obs;

  /// 不允许截图时的原因，直接作为按钮 tooltip。
  final screenshotReason = ''.obs;

  /// 运行平台改动后未重启脚本：后端对比「运行中平台」与「配置平台」得出。
  /// 为 true 时实例卡片提示「重启脚本后生效」，重启由用户自己操作。
  final needsRestart = false.obs;

  ScriptModel(this.name);

  void update(
      {ScriptState? state,
      TaskItemModel? runningTask,
      List<TaskItemModel>? pendingTaskList,
      List<TaskItemModel>? waitingTaskList,
      bool? screenshotAllowed,
      String? screenshotReason,
      bool? needsRestart}) {
    if (state != null && this.state.value != state) this.state.value = state;
    if (runningTask != null && this.runningTask.value != runningTask) {
      this.runningTask.value = runningTask;
    }
    if (pendingTaskList != null) this.pendingTaskList.value = pendingTaskList;
    if (waitingTaskList != null) this.waitingTaskList.value = waitingTaskList;
    if (screenshotAllowed != null &&
        this.screenshotAllowed.value != screenshotAllowed) {
      this.screenshotAllowed.value = screenshotAllowed;
    }
    if (screenshotReason != null &&
        this.screenshotReason.value != screenshotReason) {
      this.screenshotReason.value = screenshotReason;
    }
    if (needsRestart != null && this.needsRestart.value != needsRestart) {
      this.needsRestart.value = needsRestart;
    }
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'state': state.toJson(),
        'runningTask': runningTask.toJson(),
        'pendingTaskList': pendingTaskList.toJson(),
        'waitingTaskList': waitingTaskList.toJson()
      };
}
