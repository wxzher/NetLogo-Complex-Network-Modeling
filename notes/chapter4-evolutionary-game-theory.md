# 预备知识
## 列表
* 列表元素可以是netlogo的任意数据类型
  * [ 0 "a" [1 2 ] ]
  * (list (turtle 0)(turtle 1 ))
* 列表不可变 （immutable)
  * set new_list but-first old_list
  * 不可变，所以需要把新的列表的值去覆盖旧的列表值
* 迭代器
  * foreach,map,filter,sort-by, reduce

## 字典
* 字典： key-value 对
  * extensions [table]

* 字典可变
  * table:put,table:remove ...

* 字典可以与列表相互转换，但是性能不同
  * table:from-list / table : to-list

* 字典的key只允许以下类型
  * Numbers 数值
  * Strings 字符串
  * Booleans

* 上述元素组成的Lists

## 匿名函数
* Netlogo是函数式编程语言
* 像对待其他变量一样对待匿名函数
  * 创建、修改、传递

* 调用时才求值

```
ask turtles [fd 1]
ask turtles [run [-> fd 1]]
ask turtle 0 [set strategy [x ->fd x]]
ask turtle 0 [
  set strategy 
   [x -> ifelse-value ([color of x = red])["D"]["C"]]
  
]
ask turtles 0 [
  show (runresult strategy one-of other turtles)
]

```
# 二人博弈

![二人博弈](images/two-player-game.jpg)

```
set gain_dict table:from-list read-from-string gain_matrix
show gain_dict
show table:get gain_dict "CC"
ask turtle 0 [set strategy [-> "C"]]
ask turtle 1 [set strategy [-> "D"]]
;; 两个结果拼接起来
word (runresult [strategy] of turtle 0)(runresult [strategy] of turtle 1)
```
![turtle01](images/turtle01.jpg)

```
;; 使用到的扩展
extensions [table]
;; 全局变量
globals [
  lst
  gain_dict ;; 选择对应的回报

]
;; 海龟所拥有的属性
turtles-own [
 strategy ;; 选择的策略
  money ;; 获得的回报
]

;; 计算博弈的收获
to play [A B]
  let action_A runresult [strategy] of turtle 0
  let action_B runresult [strategy] of turtle 1
  let key (word action_A action_B)
  let gains table:get gain_dict key ;; 列表查询key-value操作
  ;; 获取列表里的值
  ask A [set money money + first gains]
  ask B [set money money + last gains]
end
;; 把money值更新到label上
to update-label
  ask turtles [
    set label money
  ]
end
```

# TIT FOR TAT


* 1980年代，罗伯特・艾克斯罗德举办了一场比赛，邀请来自世界各地的合作者参加请他们提交各自认为最优的竞争策略，以解决囚徒困的策略。通过提交各自的竞争策略，通过计算机模拟重复囚徒博弈的竞赛，看最后胜利者是谁。
  ![tit for tat](images/tit-for-tat-1.png)
  ![tit for tat](images/tit-for-tat-2.png)

* 第一轮提供了14个程序，有的程序会选择一直背叛，有的会选择一直合作，有的又背叛又合作……在互相博弈后出现的赢家叫“Tit for Tat”也就是“以牙还牙”，也可以叫“一报还一报”策略。

* 如此简单的策略能获胜是举办方没有想到的，于是第二轮又提供了63个策略程序，但依然还是“一报还一报”成为第一。

* 这个程序的假设是：第一步我假设你是好人，先合作，第二步就重复对方的策略，你怎么对我我就怎么对你。

* 再换一个解释方式，Tit for Tat也就是“以德报德，以直报怨”

  ​

![tit for tat](images/tit-for-tat.jpg)



# 二维平面上的演化博弈模型

* 均匀分布

* 初始策略随机

* 每回合随机寻找相邻对手

* 淘汰破产玩家，引入新玩家，使用优势策略（局部优势/全局优势）

* 或者允许玩家更换策略

  ```
  ;; 使用到的扩展
  extensions [table]
  ;; 全局变量
  globals [
    lst
    gain_dict ;; 选择对应的回报

  ]
  ;; 海龟所拥有的属性
  turtles-own [
   strategy ;; 选择的策略
    money ;; 总回报
    play_money ;; 博弈的回报
    memory ;; 所博弈过的对手
  ]
  to setup
    clear-all

    ;; 把博弈的选择和回报转化成table
    set gain_dict table:from-list read-from-string gain_matrix
    initial
    update-label
    reset-ticks
  end
  to go
    ask turtles
    [
      ;; 选择4个patch上的邻居中的一个
      let opp one-of turtles-on neighbors4
      ;; paly 博弈一下 自己 与 他
      play self opp
    ]
    refresh
    update-label
    tick
  end
  ;; 初始化二维平面
  to initial
    ask patches [
      ;; 每个patch上放置一个海龟
      sprout 1[
        initial-one-turtle
      ]
    ]

  end
  ;; 初始化一个海龟
  to initial-one-turtle
     ;; 初始化money
     set money 100
     ;;初始化play_money
     set play_money 0
     set shape "square"
     ;; 随机选择一种策略
     set strategy one-of (list
          [x -> altruism x]
          [x -> egoism x]
          [x -> tit-for-tat x])
     set memory table:make
  end
  ;; 对破产玩家的处理
  to refresh
    ask turtles with [money < 0]
    [
      ;; 原来的位置再创建一个海龟
      ;; 不同语境的创建命令不同，对于patch 是spout 对于 turtle 是hatch
      hatch 1 [initial-one-turtle]
      die
    ]
  end

  ;; 计算博弈的收获
  to play [A B]
    let action_B [(runresult strategy A)] of B
    let action_A [(runresult strategy B)] of A
    ;; 写入memory中
    ask A [table:put memory [who] of B action_B]
    ask B [table:put memory [who] of A action_A]
    let key (word action_A action_B)
    let gains table:get gain_dict key ;; 列表查询key-value操作
    ;; 获取列表里的值
    ask A [
      set play_money first gains
      set money money + play_money
    ]
    ask B [
      set play_money last gains
      set money money + play_money
    ]

  end
  ;; 把money值更新到label上
  to update-label
    ask turtles [
      set label money
    ]
  end
  ;; 永远无私利他的行为
  to-report altruism [opp]
    ;; 用颜色区分
    set color green
    report "C"

  end
  ;; 永远自私利己的行为
  to-report egoism [opp]
    ;; 用颜色区分
    set color red
    report "D"
  end

  ;; tit for tat
  ;; 我需要知道我博弈的对手是谁，所以需要参数
  ;; 我需要有返回值，所以是report
  to-report tit-for-tat [opp]
    ;; 用颜色区分
    set color blue
    ;;  查询列表中的值
    if table:has-key? memory [who] of opp[
      report table:get memory [who] of opp
    ]
    report "C"

  end
  ```

  ​

# 网络上的演化博弈

* 生成一个网络
  * nw:generate-small-world

* 网络邻居博弈

* 更换博弈对手
  * 时机
    * 表现不佳时
    * 死亡时
    * 随机
  * 重新连接对象
    * 随机
    * 优先连接（行为模式、网络关系）

# 练习题

1. 实现诈骗策略scam:
   * 如果对方出"C",有一定几率出“D”
   * 其他情况出“C”
2. 分析演化博弈网络的结构特征
   * 网络中心度分布变化趋势
   * 合作团簇结构稳定性