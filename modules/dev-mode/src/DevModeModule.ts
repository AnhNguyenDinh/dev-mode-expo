// import { NativeModule, requireNativeModule } from 'expo';

// declare class DevModeModule extends NativeModule<{
//     isDeviceInsecure(): boolean;
// }> {}

// export default requireNativeModule<DevModeModule>('DevMode');

import { NativeModule, requireNativeModule } from "expo";

declare class DevModeModule extends NativeModule {
  isDeviceInsecure(): boolean;
}

export default requireNativeModule<DevModeModule>("DevMode");
