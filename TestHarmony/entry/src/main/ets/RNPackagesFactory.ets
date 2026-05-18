import { RNPackageContext, RNPackage } from '@rnoh/react-native-openharmony/ts';
import { HarmonyDemoPackage } from './packages/HarmonyDemoPackage';

export function createRNPackages(ctx: RNPackageContext): RNPackage[] {
  return [
    new HarmonyDemoPackage(ctx),
  ];
}
