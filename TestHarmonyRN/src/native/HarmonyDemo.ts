import NativeHarmonyDemo from '../specs/NativeHarmonyDemo';

export function addOnHarmony(a: number, b: number): number {
  return NativeHarmonyDemo.add(a, b);
}

export function subtractOnHarmony(a: number, b: number): number {
  return NativeHarmonyDemo.subtract(a, b);
}

export function multiplyOnHarmony(a: number, b: number): number {
  return NativeHarmonyDemo.multiply(a, b);
}

export function divideOnHarmony(a: number, b: number): Promise<number> {
  return NativeHarmonyDemo.divide(a, b);
}

export function getHarmonyGreeting(name: string): Promise<string> {
  return NativeHarmonyDemo.getHarmonyGreeting(name);
}
