import {
  RNPackage,
  UITurboModule,
  UITurboModuleContext,
} from '@rnoh/react-native-openharmony/ts';
import { HarmonyDemoTurboModule } from '../turboModules/HarmonyDemoTurboModule';

export class HarmonyDemoPackage extends RNPackage {
  override getUITurboModuleFactoryByNameMap(): Map<
    string,
    (ctx: UITurboModuleContext) => UITurboModule | null
  > {
    return new Map<string, (ctx: UITurboModuleContext) => UITurboModule>()
      .set(HarmonyDemoTurboModule.NAME, (ctx) => new HarmonyDemoTurboModule(ctx));
  }
}
