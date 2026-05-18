# TestHarmonyRN

这是一个 React Native 0.72 + HarmonyOS RNOH 示例工程。当前项目已经增加了一个最小完整的 **RN 与鸿蒙 Codegen TurboModule 桥接**：RN 侧通过 TypeScript Spec 定义接口，构建时生成 C++/ArkTS 类型胶水，鸿蒙侧用 ArkTS 实现真实能力。

## 目录关系

```text
HarmonyRNDemo/
├── TestHarmonyRN/                 # React Native 工程
│   ├── src/specs/NativeHarmonyDemo.ts
│   ├── src/native/HarmonyDemo.ts
│   └── package.json
└── TestHarmony/                   # HarmonyOS 工程
    └── entry/src/main/
        ├── cpp/
        │   ├── CMakeLists.txt
        │   ├── PackageProvider.cpp
        │   └── generated/         # Codegen 生成的 C++ 胶水
        └── ets/
            ├── RNPackagesFactory.ets
            ├── generated/         # Codegen 生成的 ArkTS 类型
            ├── packages/HarmonyDemoPackage.ets
            └── turboModules/HarmonyDemoTurboModule.ets
```

## 已接入的桥接示例

RN Spec 定义在 `src/specs/NativeHarmonyDemo.ts`：

```ts
export interface Spec extends TurboModule {
  add(a: number, b: number): number;
  getHarmonyGreeting(name: string): Promise<string>;
}

export default TurboModuleRegistry.getEnforcing<Spec>('HarmonyDemo');
```

鸿蒙 ArkTS 实现在 `TestHarmony/entry/src/main/ets/turboModules/HarmonyDemoTurboModule.ets`，实现了 Codegen 生成的 `TM.HarmonyDemo.Spec`：

```ts
export class HarmonyDemoTurboModule
  extends UITurboModule
  implements TM.HarmonyDemo.Spec
{
  public static readonly NAME = TM.HarmonyDemo.NAME;

  add(a: number, b: number): number {
    return a + b;
  }

  async getHarmonyGreeting(name: string): Promise<string> {
    return `Hello ${name}, this message is from HarmonyOS ArkTS through RN Codegen.`;
  }
}
```

RN 页面 `App.tsx` 会在 HarmonyOS 环境中动态调用这个模块，并展示鸿蒙侧返回的结果。

## Codegen 生成

RN 工程的 `package.json` 已配置：

```json
{
  "harmony": {
    "codegenConfig": {
      "version": 1,
      "specPaths": ["src/specs"]
    }
  }
}
```

修改 Spec 后，在 `TestHarmonyRN` 目录执行：

```bash
npm run codegen:harmony
```

该命令会生成：

| 输出目录                                       | 内容             | 用途                        |
| ---------------------------------------------- | ---------------- | --------------------------- |
| `../TestHarmony/entry/src/main/ets/generated/` | ArkTS 类型接口   | ArkTS 模块实现时引用        |
| `../TestHarmony/entry/src/main/cpp/generated/` | C++ JSI 绑定代码 | RNOH 运行时创建 TurboModule |

## 运行流程

```text
React Native JS
  │
  ▼
TurboModuleRegistry.getEnforcing<Spec>('HarmonyDemo')
  │
  ▼
Codegen 生成的 C++ TurboModule
  │
  ▼
HarmonyDemoTurboModule.ets
  │
  ▼
HarmonyOS / ArkTS API
```

## 新增一个 TurboModule 的步骤

1. 在 `TestHarmonyRN/src/specs/` 新建 `NativeXxx.ts`，声明 `Spec extends TurboModule`。
2. 在 `TestHarmonyRN/src/native/` 封装 RN 侧调用方法。
3. 执行 `npm run codegen:harmony` 生成 C++ 和 ArkTS 类型。
4. 在 `TestHarmony/entry/src/main/ets/turboModules/` 实现生成的 `TM.Xxx.Spec`。
5. 在 `TestHarmony/entry/src/main/ets/packages/` 注册模块，并加入 `RNPackagesFactory.ets`。
6. C++ 侧 `PackageProvider.cpp` 返回 `RNOHGeneratedPackage`，让 RNOH 能创建 Codegen TurboModule。

这套链路的核心收益是：TypeScript Spec 是唯一接口来源，C++ 胶水和 ArkTS 类型由 Codegen 自动生成，RN 调用和鸿蒙实现可以在编译期尽早发现类型不一致。

## 常用命令

```bash
npm start
npm run codegen:harmony
npm test
```
