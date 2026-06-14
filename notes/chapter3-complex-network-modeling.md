# 基本SIR模型

## 设计思路
* 世界设计
  * 静态属性（规模、尺寸、边界、patches颜色）
* 交互设计
  * 设置参数
    * 人群设置（总人数、初始感染人数）
    * 空间类型（随机行走空间或网络）
    * 病毒设置（感染率、恢复率、免疫率）
  * 运行控制
    * setup
    * go

* agent 设计
  * 初始位置（随机分布或其他规则）
  * 行动（感染他人、康复、移动）
  * 状态（SIR）和状态转移
    ![SIR模型设计图](images/sir-model-design.jpg)


```
;; 基本SIR 模型
;; 一个完整的netlogo模型文件包含交互界面、世界、声明、函数和agent方法
globals [


]

to setup
  clear-all
  crt population [
    set shape "circle"
    setxy random-xcor random-ycor
    become-susceptible
  ]
  ask n-of num_initial_infection turtles [become-infected]
  reset-ticks

end


to go
  if not any? turtles with [infected?][ stop]
  random-walk
  virus-spread
  recover
  tick
 
end

to recover
  ask turtles with [infected?][
    if random-float 1 < recovery_rate[
      ifelse random-float 1 < get_resistant_rate
       [become-resistant]
      [become-susceptible]
    ]
  ]
end
to virus-spread
  ask turtles with [infected?][
    if any? other turtles with [distance myself < 1 and susceptible?][
      ask other turtles with [distance myself < 1 and susceptible?][
        if random-float 1 < infection_rate[
        become-infected
      ]
      ]
    ]

  ]
end
to random-walk
  ask turtles [lt random 90 rt random 90 fd 1]

end

to become-infected
  set color red
end

to become-resistant
  set color gray
end

to become-susceptible
  set color green
end

to-report susceptible?
  report color = green
end

to-report infected?
  report color = red
end
to-report resistant?
  report color = gray
end
```

# 白蚁

模型库-State Machine Example

# SIR模型扩展

**网络上的传播**

* 网络的类型

  * 静态：近邻网络、小世界网络、无标度网络
  * 动态：短途移动、长途移动

* 传播方向（沿着link-neighbors)

  ```
  to setup
    clear-all
    generate-small-world population network-k 0.1
    ask turtles[
      become-susceptible
    ]
    ask n-of num_of_initial_infected turtles[
      become-infected
    ]
    reset-ticks
  end
  to generate-lattice [n k]
    clear-all
    ;; 创建点
    
    crt n [set shape "circle" setxy random-xcor random-ycor]
    ask turtles [
      let k-neighbors sublist (sort-by [[?1 ?2] -> distance ?1 < distance ?2] other turtles ) 0 k
      create-links-with turtle-set k-neighbors
    ]
  end 
  to generate-small-world [ n k p]
    generate-lattice n k
     ask links [
      if random-float 1 < p [
       re-link
      ]
    ]
   
  end 
  to re-link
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
     
  end
  to random_walk
    ask one-of links [
      re-link
    ] 
  end
  to virus_spread
    ask turtles with [infected?] 
    [
      if any? link-neighbors with [susceptible?][
        ask link-neighbors with [susceptible?][
          if random-float 1 < infected_rate[
             become-infected
          ]
         
        ]
      ] 
    ]
  end
  ```

  ​

**症状**

* 潜伏期和传染期

  * global[mean_latest_period mean_infectious_period]

  * turtles-own[latent_period infectious_perid]

  * 按随机分布生成每个turtle的潜伏期、传染期、假设为指数分布：

    random-exponential mean_latent_period

* 症状显著性（无症状、有症状）

  * globals[has_symptom_ratio];有症状感染者占全部感染者比例
  * turtles-own[has_symptom?]

**防疫政策**

* 隔离
  * turtles-own[quarantine_period_left]
  * 有症状隔离
  * 监测阳性隔离
  * 隔离时间 quarantine_period
* 检测
  * turtles-own [tested-positive?]
  * 检测范围
    * 检测密切接触者 link-neighbors
    * 检测全员
* 限制旅行、全员居家
* 成本
  * 每人每tick费用：隔离成本 / 检测成本 / 居家成本
  * cost_quarantine / cost_test / cost_lockdown

![隔离模型](images/quarantine-model.jpg) 

* 三个平行的状态：感染状态、检测状态、行动状态。用此来设计模型。
* 防疫政策。
# 行为空间实验
可以批量去运行程序，记录程序运行结果

# 总结
* 有限状态机
  * 状态空间的最优化表达（合理设计维度）
  * 用变量或函数（reporter）表达状态
  * 用状态行为和状态转移条件绑定在agent行为上

* 设计模型
  * 全局假设、agent行为、宏观行为
  * 一种方法对应一种数据操作，通过参数设计实现复用

* 使用nw扩展快速建立网络