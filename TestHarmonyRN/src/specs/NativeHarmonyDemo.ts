import type {TurboModule} from 'react-native';
import {TurboModuleRegistry} from 'react-native';

export interface Spec extends TurboModule {
  // 原有方法
  add(a: number, b: number): number;
  getHarmonyGreeting(name: string): Promise<string>;

  // 计算器四则运算
  subtract(a: number, b: number): number;
  multiply(a: number, b: number): number;
  divide(a: number, b: number): Promise<number>;
}

export default TurboModuleRegistry.getEnforcing<Spec>('HarmonyDemo');
