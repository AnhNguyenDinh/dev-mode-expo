package expo.modules.devmode

import expo.modules.kotlin.modules.Module
import expo.modules.kotlin.modules.ModuleDefinition

class DevModeModule : Module() {
  override fun definition() = ModuleDefinition {
    Name("DevMode")
  }
}
