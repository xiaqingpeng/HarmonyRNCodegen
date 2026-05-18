# TestHarmonyRN

这是一个 React Native 0.72 + HarmonyOS RNOH 示例工程。当前项目已经实现了一个完整的 **RN 与鸿蒙 Codegen TurboModule 桥接计算器**：RN 侧通过 TypeScript Spec 定义接口，构建时生成 C++/ArkTS 类型胶水，鸿蒙侧用 ArkTS 实现真实能力。

## 目录关系

```text
HarmonyRNDemo/
├── TestHarmonyRN/                 # React Native 工程
│   ├── src/specs/NativeHarmonyDemo.ts   # TurboModule 接口定义（Codegen 输入）
│   ├── src/native/HarmonyDemo.ts        # RN 侧封装调用
│   ├── App.tsx                          # 计算器 UI
│   └── package.json
└── TestHarmony/                   # HarmonyOS 工程
    └── entry/src/main/
        ├── cpp/
        │   ├── CMakeLists.txt
        │   ├── PackageProvider.cpp          # 手写 Package 注册（绕开 codegen 生成的版本）
        │   └── generated/                   # Codegen 生成的 C++ 胶水
        │       ├── HarmonyDemo.h
        │       ├── HarmonyDemo.cpp
        │       └── RNOHGeneratedPackage.h   # ⚠️ 由 codegen 生成，不要手动修改
        └── ets/
            ├── RNPackagesFactory.ets
            ├── generated/                   # Codegen 生成的 ArkTS 类型
            │   └── turboModules/HarmonyDemo.ts
            ├── packages/HarmonyDemoPackage.ets
            └── turboModules/HarmonyDemoTurboModule.ets
```

## 已接入的桥接示例：计算器

RN Spec 定义在 `src/specs/NativeHarmonyDemo.ts`：

```ts
export interface Spec extends TurboModule {
  add(a: number, b: number): number;
  subtract(a: number, b: number): number;
  multiply(a: number, b: number): number;
  divide(a: number, b: number): Promise<number>;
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

  add(a: number, b: number): number { return a + b; }
  subtract(a: number, b: number): number { return a - b; }
  multiply(a: number, b: number): number { return a * b; }

  async divide(a: number, b: number): Promise<number> {
    if (b === 0) throw new Error('除数不能为零');
    return a / b;
  }

  async getHarmonyGreeting(name: string): Promise<string> {
    return `Hello ${name}, this message is from HarmonyOS ArkTS through RN Codegen.`;
  }
}
```

`App.tsx` 是一个仿 iOS 风格的计算器 UI，在 HarmonyOS 环境中每次按下 `=` 都会通过 TurboModule 桥调用鸿蒙侧的运算实现。在非 Harmony 平台（iOS/Android）上自动降级为 JS mock，方便本地开发调试。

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

| 输出目录 | 内容 | 用途 |
| --- | --- | --- |
| `../TestHarmony/entry/src/main/ets/generated/` | ArkTS 类型接口 | ArkTS 模块实现时引用 |
| `../TestHarmony/entry/src/main/cpp/generated/` | C++ JSI 绑定代码 | RNOH 运行时创建 TurboModule |

## ⚠️ 已知 Codegen 兼容性问题

当前使用的 `@rnoh/react-native-openharmony@0.72.53` 与 codegen 工具生成的代码存在两处 API 不匹配，每次执行 `npm run codegen:harmony` 后需要手动修复：

### 1. `generated/turboModules/HarmonyDemo.ts` — 错误的 import 路径

生成的文件会包含：
```ts
import { Tag } from "../../ts"  // ❌ 路径错误且 Tag 未被使用
```
删除这一行即可。`Tag` 在该文件中没有任何引用。

### 2. `generated/RNOHGeneratedPackage.h` — 调用不存在的方法

生成的文件会调用 `ctx.shadowViewRegistry->getComponentName(ctx.tag)`，但该方法在 0.72.53 的 `ShadowViewRegistry` 中不存在。

**解决方案（已应用）**：`PackageProvider.cpp` 不再 `#include "generated/RNOHGeneratedPackage.h"`，改为在文件内直接定义 `AppPackage`，手动注册 TurboModule。这样 codegen 重新生成 `RNOHGeneratedPackage.h` 也不会影响构建。

## 运行流程

```text
React Native JS
  │
  ▼
TurboModuleRegistry.getEnforcing<Spec>('HarmonyDemo')
  │
  ▼
Codegen 生成的 C++ TurboModule（HarmonyDemo.h / .cpp）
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
4. 按上方"已知兼容性问题"修复生成文件中的两处错误。
5. 在 `TestHarmony/entry/src/main/ets/turboModules/` 实现生成的 `TM.Xxx.Spec`。
6. 在 `TestHarmony/entry/src/main/ets/packages/` 注册模块，并加入 `RNPackagesFactory.ets`。
7. 在 `PackageProvider.cpp` 的 `AppTurboModuleFactoryDelegate::createTurboModule` 中添加对应的 `if` 分支。

这套链路的核心收益是：TypeScript Spec 是唯一接口来源，C++ 胶水和 ArkTS 类型由 Codegen 自动生成，RN 调用和鸿蒙实现可以在编译期尽早发现类型不一致。

## 常用命令

```bash
# 启动 Metro bundler
npm start

# 重新生成 Codegen 胶水（生成后需手动修复上述两处兼容性问题）
npm run codegen:harmony

# 运行测试
npm test
```
