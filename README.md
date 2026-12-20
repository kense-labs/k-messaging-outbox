# k-messaging-outbox

K0572 · 事务发件箱 · **v0.1.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

事务发件箱幂等入队：强制活跃事务上下文、按幂等键去重防重复投递及有界发件箱容量保护。

## 架构与安装

根门面 [`messaging_outbox.k`](messaging_outbox.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import messaging_outbox;`：

```sh
k add kense-labs/k-messaging-outbox --version "^0.1.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](messaging_outbox.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：活跃/无事务标志、首次与重复幂等键、空键拒绝及发件箱满表边界组合。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
