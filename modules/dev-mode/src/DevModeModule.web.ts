import { registerWebModule, NativeModule } from 'expo';

class DevModeModule extends NativeModule<{}> {}

export default registerWebModule(DevModeModule, 'DevModeModule');
