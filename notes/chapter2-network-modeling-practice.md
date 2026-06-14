# 前置条件

* 你为什么需要Agent-Based Modeling?
  * 研究对象（complicated VS complex)
  * 研究方法（统计 VS ABM）

* 复杂网络基础理论
  * 网络生成模型
  * 网络结构分析方法

# 概念

* Agent
  * observer：观察者
  * patches：瓦片
  * turtles：海龟
* context
  * 搞清楚是谁在做，主体是谁
  * myself ：谁发出的命令
  * self：谁做这个命令

# 基础语法
* crt,ask,with,of
* show,watch,inspect

# 用link建立网络

* 关键字：one-of 随机一条  other 其他
* 方法：create-link/links-with/to/from 一条/多条
* 关键字：with 筛选条件
* 关键词：member? 是否成员
  * member? value list
  * member? string1 string2
  * member? agent agentset
* 关键词：my-links  点的边数量
* 关键字：link-neighbors 连边的邻居

```
crt 10[set shape "circle" fd 10]
ask turtles[create-links-with other turtles]
;将with 替换成 to / from 即为有向连接
;每个turtle只尝试建立一条边
ask links [die]
ask turtles [crate-link-with one-of other turtles]
show [count my-links] of turtles
; 观察点的中心度
ask links [die]
； 只和未连接的turtles尝试建立link
ask turtles [create-link-with one-of other turtles with
 [not member?myself link-neighbors]
]
```

# 编写模型文件

模型文件由交互控件、自定义turtle、自定义变量和自定义方法组成

* 定义全局变量
  * global[population...]
  * 建立输入控件自动建立全局变量
* breed[people person]
* people-own [ height weight...]
* to ... end；无返回值方法
* to-report ...report ...end；带返回值反复值

```
to create-networks[population];;声明变量
  clear-all
  crt 10 [fd 3 set shape "circle"]
  ask turtles [create-link-with one-of other turtles with [not member? myself link-neighbors]]
end

to-report degree-of-network
  report [count my-links] of turtles
end
```

# 全连接网

* step1:生成点 crt ...
* step2:建立连接（所有人到所有人）create-links-with ...
* 关键字：layout-circle
  * layout-circle agentset radius
  * layout-circle list-of-turtles radius

封装成无返回值函数：

```
to generate-full-connect[n]
  clear-all
  crt n [set shape "circle"]
  layout-circle turtles 10;;环形布局
  ask turtles [create-links-with other turtles]
end
```

```
to generate-full-connect
  clear-all
  crt population [
    set shape "circle"
    layout-circle turtles 5 ;;环形布局
   ]
  
  ask turtles [create-link-with one-of other turtles with[not member? myself link-neighbors]]
end


to-report degree-of-network
  report count [my-links] of turtles
end
```

# E-R随机网

http://swarma.org?p=19788

* G(n,M)
  * step1:建立n个点
  * step2:建立M条边
* G(n,p)
  * step1:建立n个点
  * 遍历两点，有概率p建立边
    * 方法1：用foreach遍历
    * 方法2：用全连接网的links遍历

```
;;第一种方式
to ER-graph[n M]
  clear-all
  crt n [
    set shape "circle"
    layout-circle turtles 5
  ]
  
  repeat M [ask one-of turtles [create-link-with one-of other turtles with[not member? myself link-neighbors]]]
end
;;第二种方式
to generate-full-connect
  ask turtles [create-links-with other turtles]
end
to ER-graph2 [n p]
  clear-all
  ;; 创建点
  crt 10 [set shape "circle" layout-circle turtles 5]
  generate-full-connect
  ;; 有概率地消失
  ask links[
    if random-float 1 >= p [die]
  ]
end

```

# 规则网

* 关键字 sort-by 排序
  * sort-by reporter list
  * sort-by reporter agentset
* 关键字 sublist 切片
  * sublist list position1 position2
* 关键字 turtle-set
  * 转变类型

step1 ：建立n个点

 	环形布局、二维随机布局

step2：每个turtle连接k个近邻

 	2.1：找到k个近邻

```
let k-neighbours (turtle-set sublist
	sort-by[[?1?2]-> distance?1 <distacnce ?2] other turtles 0 k
```

 	2.2: 连接k个近邻

```
to generate-lattice [n k]
  clear-all
  ;; 创建点
  crt n [set shape "circle" layout-circle turtles 10]
  ask turtles [
    let k-neighbors sublist (sort-by [[?1 ?2] -> distance ?1 < distance ?2] other turtles ) 0 k
    create-links-with turtle-set k-neighbors
  ]
end 
```

# Watt-stronggatz 小世界网

## step1 ：生成规则网

环形布局、二维随机布局

## step2：所有边以概率p重连

if random-float 1 <p [create-link-with]

## step3:输出重连前后的集聚系数和最短距离

使用network扩展：

​	extensions[nw]

​	平均最短距离：nw:mean-path-length

​	平均集聚系数：mean[nw:clustering-coefficient] of turtles

```
to generate-small-world [ n k p]; n - population , k - nearest neighbor , p - relink probability
  generate-lattice n k
  ask links [
    if random-float 1 < p [
      ;; 选择一个端点，连接另一个新的端点
      ;; 选择一个端点
      let selected_node one-of both-ends
      ;; 原边的另一个端点
      let previous_node one-of both-ends with [self != selected_node]
      
      ask selected_node[
        ;; 不能是原边的端点,连接另一个新的端点
        let new_node one-of other turtles with [self != previous_node] 
        create-link-with new_node
        
      ]
      ;; 删除原来的点
      die
    ]
  ]
end 
```

# Barabasi-Albert 网

## step1:初始化两点一边

## step2：循环执行

​	2.1 创建一个点

​	2.2 连接一条随机边的随机端点

​	one-of [both-ends] of one-of links

​	2.3 更新plot

​	绘制分布图

​	更新中心度分布：histogram [count my-links ] of turtles

```
to genreate-BA [n]
  clear-all
  ;; 时间步
  reset-ticks
  crt 2 [set shape "circle" fd 2]
  ask turtles [create-links-with other turtles]
  repeat n [
    crt 1 [
   set shape "circle" 
      create-link-with one-of [both-ends] of one-of links
      layout-circle turtles 10
  ]
    tick
  ]
    
end
```

# 利用nw进行网络结构分析

## 中心度

## 距离

## 集聚

## 团簇/社区结构
* nw:bicomponent-clusters
* nw:weak-component-clusters
* nw:louvain-communities 
* nw:maximal-cliques 
* nw:biggest-maximal-cliques

# 贡献度

## step 1:建立网络
turtle-own [facotr]
.....

## step2:
* 便利点
  * 2.1 计算该点评估值p0
    可使用联通性、平均路径长度
  * 2.2 生成不包含该点的网络
    nw:set-context turtles with [self != t] links with [not member? t both-ends]
  * 2.3 计算不包含该点的网络评估值p1
  * 2.4 计算该点贡献度 = (p0 - p1) /p0
  * 2.5 统计全部网络节点平均贡献度

```

to path-length-factor
  show nw:mean-path-length 
  ask turtles[
    ; 生成不包含该点的网络
    nw:set-context (other turtles)(links with [not member? myself both-ends])
    show nw:mean-path-length 
    nw:set-context turtles links
  ]
    
end
```

# 课后习题

1. 生成一个n*m 的二维规则网络，G（n,m,k), k为连边数
2. 