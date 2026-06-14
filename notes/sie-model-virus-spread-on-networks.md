## 病毒传播的SIR模型

**学习目标**

- 网络上的SIR模型如何用Netlogo建模网络
- In-radius等语法
- Self与myself的区别
- 如何简单地实现偏好依附规则

**模型简介**

- 将人群分成三种状态：
  - S: 易感态、疑似态（Susceptibility）
  - I: 感染态（Infection）
  - R: 恢复态（Recovery）
- 三种状态彼此之间可以以一定的概率彼此之间相互转换

## Netlogo中的Link对象

* Links集合
  * Link对象
  * 属性：
    * links集合、
    * end1,end2属性，
    * link-neighbors集合(Turtles)
* Link有关的函数：
  * Create-links-from
  * Create-links-to
  * In-links-neighbors
  * In-links-fromlayout-spring
## in-radius函数
* agentset in-radius number

* 返回在agentset中所有元素与当前的agent距离在number范围以内的所有agentset集合（包括当前agent自己）

  ```
  ask turtles [ 
       ask patches in-radius 3 [ 
              set pcolor red 
       ]
   ]
   ;; each turtle makes a red "splotch" around itself
  ```

## Self与Myself的区别

* 语境问题：
  * Ask turtles[  …]，语境为当前的Turtle
  * Myself：[]的上一层的对象
  * Self为当前对象

```
ask turtles[
  let potential other turtles in-radius link-radius with [not link-neighbor? myself]
  create-links-with potential
]
```

## 弹簧算法：layout-spring

* 一种网络可视化的方法
* 将每个节点视作小球，连边视作弹簧，并且小球之间有斥力，弹簧之间有拉力。
* 通过受力产生运动

```
layout-spring turtle-set link-set spring-constant spring-length repulsion-constant
```

## 无标度网络

* 生长 :每个时间步，增加一个节点，该节点携带了m条边

* 偏好依附:新增加的节点与已有的节点i建立连接的概率正比于节点度k(i)所占总的网络度的比例

![无标度](images/scale-free-network.png)

## 改进网络模型
* 随机选择m个节点作为起始点
* 随机选择m条连边，把每条连边的任意一个项点作为终止点
* 将起始点和终止点相连 

```
to add-hyper-links
  ;增加远程连接，并且按照偏好依附规则
  ;; 选择n个turtles
  ask n-of num-of-hyper-links turtles[
    ;; 任选一个连边的端点
    let attached [one-of both-ends] of one-of links
    ;; 检查是否在当前的邻居或者是自己
    if not link-neighbor? attached and not (self = attached)[
      create-link-with attached
    ]
  ]
  repeat 100
  [
    layout-spring turtles links 0.3 (world-width / (sqrt number-of-nodes)) 1
  ]
  ask links [ set color white ]
end
```

