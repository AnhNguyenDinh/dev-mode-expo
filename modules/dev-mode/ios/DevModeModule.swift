import ExpoModulesCore

public class DevModeModule: Module {
  public func definition() -> ModuleDefinition {
    Name("DevMode")
    Function("isDeviceInsecure") { () -> Bool in
      return self.checkIsDeviceInsecure()
    }
  }
  private func checkIsDeviceInsecure() -> Bool {
    // 1. Kiểm tra Jailbreak (Áp dụng cho mọi phiên bản iOS, đặc biệt quan trọng ở iOS 15 trở xuống)
    if isJailbroken() {
      return true
    }

    // 2. Kiểm tra xem có đang bị cắm cáp Debug trực tiếp hay không (Mọi bản iOS)
    if isDebuggerAttached() {
      return true
    }

    // 3. Kiểm tra công tắc Developer Mode trong Settings (Chỉ có từ iOS 16+)
    if #available(iOS 16.0, *) {
      if isDeveloperModeEnabled() {
        return true
      }
    }

    // Nếu không dính trường hợp nào ở trên -> Máy an toàn
    return false
  }

  // MARK: - Các hàm bổ trợ (Helper Functions)

  /// Kiểm tra Developer Mode (iOS 16+)
  private func isDeveloperModeEnabled() -> Bool {
    var value: Int32 = 0
    var size = MemoryLayout<Int32>.size
    let result = sysctlbyname("security.mac.amfi.developer_mode_status", &value, &size, nil, 0)
    
    // Kết quả = 0 là truy vấn thành công, value = 1 nghĩa là Developer Mode đang BẬT
    return result == 0 && value == 1
  }

  /// Kiểm tra active debugger (Dành cho trường hợp đang bị can thiệp bởi Xcode/LLDB)
  private func isDebuggerAttached() -> Bool {
    var name = [CTL_KERN, KERN_PROC, KERN_PROC_PID, getpid()]
    var info = kinfo_proc()
    var size = MemoryLayout.size(ofValue: info)
    let result = sysctl(&name, UInt32(name.count), &info, &size, nil, 0)
    
    if result == 0 {
      return (info.kp_proc.p_flag & P_TRACED) != 0
    }
    return false
  }

  /// Kiểm tra dấu hiệu Jailbreak phổ biến trên các dòng máy (Đặc biệt là iOS 15 trở xuống)
  private func isJailbroken() -> Bool {
    let jailbreakPaths = [
      "/Applications/Cydia.app",
      "/Library/MobileSubstrate/MobileSubstrate.dylib",
      "/bin/bash",
      "/usr/sbin/sshd",
      "/etc/apt",
      "/private/var/lib/apt/"
    ]
    
    for path in jailbreakPaths {
      if FileManager.default.fileExists(atPath: path) {
        return true
      }
    }
    
    // Thử nghiệm ghi file ngoài Sandbox (Chỉ máy Jailbreak mới ghi được)
    do {
      try "test".write(toFile: "/private/expo_security_test.txt", atomically: true, encoding: .utf8)
      // Nếu ghi thành công mà không báo lỗi -> Máy đã bị Jailbreak
      try? FileManager.default.removeItem(atPath: "/private/expo_security_test.txt")
      return true
    } catch {
      // Báo lỗi nghĩa là Sandbox hoạt động tốt -> Máy an toàn
      return false
    }
  }
}