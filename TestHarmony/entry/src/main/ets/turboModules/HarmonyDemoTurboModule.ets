import { UITurboModule, UITurboModuleContext } from '@rnoh/react-native-openharmony/ts';
import { TM } from '../generated';

export class HarmonyDemoTurboModule extends UITurboModule implements TM.HarmonyDemo.Spec {
  public static readonly NAME = TM.HarmonyDemo.NAME;

  public constructor(ctx: UITurboModuleContext) {
    super(ctx);
  }

  add(a: number, b: number): number {
    return a + b;
  }

  subtract(a: number, b: number): number {
    return a - b;
  }

  multiply(a: number, b: number): number {
    return a * b;
  }

  async divide(a: number, b: number): Promise<number> {
    if (b === 0) {
      throw new Error('除数不能为零');
    }
    return a / b;
  }

  async getHarmonyGreeting(name: string): Promise<string> {
    return `Hello ${name}, this message is from HarmonyOS ArkTS through RN Codegen.`;
  }
}
