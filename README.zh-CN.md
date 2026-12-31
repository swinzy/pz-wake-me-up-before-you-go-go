# [Bugfix] Wake Me Up Before You Go-Go

<p align="center">
  <a href="README.md">English</a> ·
  <a href="README.uk.md">Українська</a>
</p>

<p align="center">
  <img src="preview.png" alt="Wake Me Up Before You Go-Go" width="240">
</p>

<p align="center">
  <a href="https://steamcommunity.com/sharedfiles/filedetails/?id=3866887239"><img src="https://img.shields.io/badge/Steam_%E5%88%9B%E6%84%8F%E5%B7%A5%E5%9D%8A-%E8%AE%A2%E9%98%85-2a475e?style=for-the-badge" alt="Steam 创意工坊：订阅"></a>
</p>

## 服务器启动后，动物不再冻住和隐形

Project Zomboid（Build 42.23.0）多人服务器模组。

## 问题
服务器启动后，畜牧区里的动物可能全部不见。它们还在存档里，只是一动不动，谁也看不见。重进游戏也没有用。

如果有东西让这片区域保持加载，比如一辆没熄火的车，或一个开着的炉子，就会出现这个问题。服务器一启动，游戏就加载这片区域，误以为畜牧区一直都是加载好的，于是始终没有唤醒里面的动物。

## 模组做什么
服务器启动时，在加载任何地图之前，用游戏自己的函数把畜牧区标记为未加载。等畜牧区加载好，游戏就会照常唤醒动物。除此之外模组什么都不做，也不会改动动物。

## 须知
- 下次启动服务器时生效。因为这个错误而不见的动物，到时就会回来。
- 只有服务器会用到它，但和服务器的其他模组一样，玩家也要装。单人游戏里它什么都不做：那里没有出现这个错误。
- 对待在畜牧区里的 Companion Dogs 模组的狗也有效。
- 和平时加载畜牧区一样，游戏会按年龄重新计算动物的体重和大小。
- 没有选项。可以随时添加或移除，它不保存任何东西。
- 这个模组只是绕过游戏本身的一个错误，该错误仍然存在。

## 已知限制
以下两点是从游戏代码里看出来的，没有实际测试：
- 如果畜牧区横跨游戏的四个地图区域（每个 64 x 64 格），其中某个区域比畜牧区的两个对角加载得晚，那里的动物可能仍会冻住。
- 动物自己走进所在区域已经加载的畜牧区时，可能会冻住。

遇到这两种情况，让畜牧区重新加载一次，动物应该就会醒来：关掉那里的引擎和炉子，所有玩家离开约半分钟再回来。

## 测试
`tests/` 里是供 [pz-dev](https://github.com/swinzy/pzdev-cli) 使用的测试，每个测试有一台服务器和一个客户端。它们需要能重启服务器的测试工具，以及没有僵尸的世界。
- `bug_without_mod.lua` 展示游戏的错误。
- `restart.lua` 装上模组做同样的事，然后在服务器崩溃后再做一次。

测试是在 Linux 上、不用 Steam 进行的。

## 许可证
MIT，图片除外：见 [LICENSE](LICENSE) 和 [LICENSE-ARTWORK.md](LICENSE-ARTWORK.md)。

---

- [Steam 创意工坊](https://steamcommunity.com/sharedfiles/filedetails/?id=3866887239)
- 创意工坊 ID：`3866887239`
- 模组 ID：`WakeMeUpBeforeYouGoGo`
