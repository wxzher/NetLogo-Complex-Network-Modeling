;; SIR模型

globals
[
  ;; 总花费
  total_cost
]

turtles-own[
  latent_period
  infectious_period
  has_sympton?
  quarantine_period_left
  tested_positive?
]

to setup
  clear-all
  generate-small-world population network-k 0.1
  ask turtles[
    set size 0.6
    become-susceptible
    ifelse random-float 1 < has_sympton_ratio
    [set has_sympton? true ]
    [set has_sympton? false ]
    set tested_positive? false
  ]
  ask n-of num_of_initial_infected turtles[
    become-infected
  ]
  reset-ticks
end

to go
  if not any? turtles with [infected?][stop]
  random_walk
  virus_spread
  recover
  test
  quarantine
  tick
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
  ;; 没有全员居家隔离的时候才能重连
  if not lockdown?[
     ask one-of links [
    re-link
    ]
  ]


end
to virus_spread
  ;; 在传染期而且不在隔离期
  ask turtles with [infectious? and not in_quarantine?]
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
to recover
  ask turtles with [infected?]
  [
   ifelse latent_period > 0
    [ ;; 潜伏期没有过完
      set latent_period latent_period - 1
    ]
    [ ;;潜伏期已经过完
      set infectious_period infectious_period - 1
      set has_sympton? true

    ]
    if infectious_period <= 0
    [
      ;; 核酸为阴性
      set tested_positive? false
      ifelse random-float 1 < resistant_rate
      [become-resistant]
      [become-susceptible]
    ]

  ]

end
;; 检测
to test
  ;; 对已知的感染者的密接进行检测
  if test_contact?[


    ;; 有症状且在感染期
    ask turtles with [has_sympton? and infectious?]
    [
      ;; 检测成本

      set total_cost total_cost + cost_test

      ;; 假设检测出现假阴性/假阳性
      if random-float 1 > 0.01 [
        set tested_positive? true
      ]
      ;; 对密接进行检测
      ask link-neighbors[
        ;; 检测成本
        set total_cost total_cost + cost_test
        if infected?[
          if random-float 1 > 0.01 [
            set tested_positive? true
          ]

        ]
      ]
    ]

]
  ;; 对全员检测
  if test_all? [
    ;; 检测成本
    set total_cost total_cost + cost_test * count turtles
    ask turtles with [infected?]
    [
      if random-float 1 > 0.01 [
       set tested_positive? true

      ]

    ]
  ]


end
;; 隔离
to quarantine
 ;; 处在传染期且有症状隔离
  if quarantine_sympton?[
    ask turtles with [ infectious? and has_sympton? and not in_quarantine?]
    [ ;; 复制隔离时间
      set quarantine_period_left quarantine_period_standard
      ;; 突出显示
      set shape "triangle"
    ]
  ]
  ;; 阳性隔离
  if quarantine_positive?[
    ask turtles with [not in_quarantine?][
      if tested_positive?[
        set quarantine_period_left quarantine_period_standard
        set shape "triangle"
      ]
    ]
  ]
  ;; 减少隔离天数
  ask turtles with [in_quarantine?]
  [
    ;; 隔离成本
    set total_cost total_cost + cost_quarantine
    ;; 减一天
    set quarantine_period_left quarantine_period_left - 1
    ;; 解除隔离
    if quarantine_period_left <= 0[
      set shape "circle"
    ]

  ]



end


to become-susceptible
  set color green
end

to become-infected
  ;; 给其加上潜伏期和感染期
  ;; 随机的潜伏期和感染期有固定的平均指数
  set latent_period random-exponential mean_latent_period
  set infectious_period  random-exponential mean_infectious_period
  set color red
end

to become-resistant
  set color gray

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
;; 是否处于隔离状态
to-report in_quarantine?
  report quarantine_period_left > 0
end
;; 是否具有传染性
to-report infectious?
  ;; 不处在潜伏期处在传染期
  report latent_period <= 0 and infectious_period > 0
end
@#$#@#$#@
GRAPHICS-WINDOW
304
10
741
448
-1
-1
13.0
1
10
1
1
1
0
1
1
1
-16
16
-16
16
1
1
1
ticks
30.0

BUTTON
222
146
285
179
NIL
go\n
T
1
T
OBSERVER
NIL
NIL
NIL
NIL
1

SLIDER
18
29
190
62
population
population
0
500
408.0
1
1
NIL
HORIZONTAL

SLIDER
15
126
187
159
infected_rate
infected_rate
0
1
0.63
0.01
1
NIL
HORIZONTAL

SLIDER
11
178
183
211
recovery_rate
recovery_rate
0
1
0.35
0.01
1
NIL
HORIZONTAL

SLIDER
13
237
185
270
resistant_rate
resistant_rate
0
1
0.33
0.01
1
NIL
HORIZONTAL

SLIDER
14
80
189
113
num_of_initial_infected
num_of_initial_infected
0
100
26.0
1
1
NIL
HORIZONTAL

PLOT
20
326
285
476
SIR
NIL
NIL
0.0
10.0
0.0
10.0
true
true
"" ""
PENS
"S" 1.0 0 -13840069 true "" "plot count turtles with [susceptible?]"
"I" 1.0 0 -2674135 true "" "plot count turtles with [infected?]"
"R" 1.0 0 -5987164 true "" "plot count turtles with [resistant?]"

BUTTON
220
59
286
92
NIL
setup\n
NIL
1
T
OBSERVER
NIL
NIL
NIL
NIL
1

SLIDER
15
281
187
314
network-k
network-k
0
100
6.0
1
1
NIL
HORIZONTAL

SLIDER
765
36
939
69
mean_latent_period
mean_latent_period
0
100
6.0
1
1
NIL
HORIZONTAL

SLIDER
768
83
941
116
mean_infectious_period
mean_infectious_period
0
100
9.0
1
1
NIL
HORIZONTAL

SLIDER
770
138
944
171
has_sympton_ratio
has_sympton_ratio
0
1
0.72
0.01
1
NIL
HORIZONTAL

SWITCH
771
189
943
222
quarantine_sympton?
quarantine_sympton?
0
1
-1000

SWITCH
768
235
952
268
quarantine_positive?
quarantine_positive?
0
1
-1000

SWITCH
768
278
942
311
test_contact?
test_contact?
0
1
-1000

SWITCH
767
329
939
362
test_all?
test_all?
1
1
-1000

SLIDER
766
375
938
408
test_freq
test_freq
0
100
11.0
1
1
NIL
HORIZONTAL

SLIDER
317
457
489
490
cost_quarantine
cost_quarantine
0
100
3.0
1
1
NIL
HORIZONTAL

SLIDER
521
458
693
491
cost_test
cost_test
0
100
10.0
1
1
NIL
HORIZONTAL

SLIDER
715
456
944
489
quarantine_period_standard
quarantine_period_standard
0
100
15.0
1
1
NIL
HORIZONTAL

PLOT
31
533
231
683
plot 1
NIL
NIL
0.0
10.0
0.0
10.0
true
false
"" ""
PENS
"default" 1.0 0 -16777216 true "" "plot total_cost"

SWITCH
771
417
898
450
lockdown?
lockdown?
0
1
-1000

@#$#@#$#@
## WHAT IS IT?

(a general understanding of what the model is trying to show or explain)

## HOW IT WORKS

(what rules the agents use to create the overall behavior of the model)

## HOW TO USE IT

(how to use the model, including a description of each of the items in the Interface tab)

## THINGS TO NOTICE

(suggested things for the user to notice while running the model)

## THINGS TO TRY

(suggested things for the user to try to do (move sliders, switches, etc.) with the model)

## EXTENDING THE MODEL

(suggested things to add or change in the Code tab to make the model more complicated, detailed, accurate, etc.)

## NETLOGO FEATURES

(interesting or unusual features of NetLogo that the model uses, particularly in the Code tab; or where workarounds were needed for missing features)

## RELATED MODELS

(models in the NetLogo Models Library and elsewhere which are of related interest)

## CREDITS AND REFERENCES

(a reference to the model's URL on the web if it has one, as well as any other necessary credits, citations, and links)
@#$#@#$#@
default
true
0
Polygon -7500403 true true 150 5 40 250 150 205 260 250

airplane
true
0
Polygon -7500403 true true 150 0 135 15 120 60 120 105 15 165 15 195 120 180 135 240 105 270 120 285 150 270 180 285 210 270 165 240 180 180 285 195 285 165 180 105 180 60 165 15

arrow
true
0
Polygon -7500403 true true 150 0 0 150 105 150 105 293 195 293 195 150 300 150

box
false
0
Polygon -7500403 true true 150 285 285 225 285 75 150 135
Polygon -7500403 true true 150 135 15 75 150 15 285 75
Polygon -7500403 true true 15 75 15 225 150 285 150 135
Line -16777216 false 150 285 150 135
Line -16777216 false 150 135 15 75
Line -16777216 false 150 135 285 75

bug
true
0
Circle -7500403 true true 96 182 108
Circle -7500403 true true 110 127 80
Circle -7500403 true true 110 75 80
Line -7500403 true 150 100 80 30
Line -7500403 true 150 100 220 30

butterfly
true
0
Polygon -7500403 true true 150 165 209 199 225 225 225 255 195 270 165 255 150 240
Polygon -7500403 true true 150 165 89 198 75 225 75 255 105 270 135 255 150 240
Polygon -7500403 true true 139 148 100 105 55 90 25 90 10 105 10 135 25 180 40 195 85 194 139 163
Polygon -7500403 true true 162 150 200 105 245 90 275 90 290 105 290 135 275 180 260 195 215 195 162 165
Polygon -16777216 true false 150 255 135 225 120 150 135 120 150 105 165 120 180 150 165 225
Circle -16777216 true false 135 90 30
Line -16777216 false 150 105 195 60
Line -16777216 false 150 105 105 60

car
false
0
Polygon -7500403 true true 300 180 279 164 261 144 240 135 226 132 213 106 203 84 185 63 159 50 135 50 75 60 0 150 0 165 0 225 300 225 300 180
Circle -16777216 true false 180 180 90
Circle -16777216 true false 30 180 90
Polygon -16777216 true false 162 80 132 78 134 135 209 135 194 105 189 96 180 89
Circle -7500403 true true 47 195 58
Circle -7500403 true true 195 195 58

circle
false
0
Circle -7500403 true true 0 0 300

circle 2
false
0
Circle -7500403 true true 0 0 300
Circle -16777216 true false 30 30 240

cow
false
0
Polygon -7500403 true true 200 193 197 249 179 249 177 196 166 187 140 189 93 191 78 179 72 211 49 209 48 181 37 149 25 120 25 89 45 72 103 84 179 75 198 76 252 64 272 81 293 103 285 121 255 121 242 118 224 167
Polygon -7500403 true true 73 210 86 251 62 249 48 208
Polygon -7500403 true true 25 114 16 195 9 204 23 213 25 200 39 123

cylinder
false
0
Circle -7500403 true true 0 0 300

dot
false
0
Circle -7500403 true true 90 90 120

face happy
false
0
Circle -7500403 true true 8 8 285
Circle -16777216 true false 60 75 60
Circle -16777216 true false 180 75 60
Polygon -16777216 true false 150 255 90 239 62 213 47 191 67 179 90 203 109 218 150 225 192 218 210 203 227 181 251 194 236 217 212 240

face neutral
false
0
Circle -7500403 true true 8 7 285
Circle -16777216 true false 60 75 60
Circle -16777216 true false 180 75 60
Rectangle -16777216 true false 60 195 240 225

face sad
false
0
Circle -7500403 true true 8 8 285
Circle -16777216 true false 60 75 60
Circle -16777216 true false 180 75 60
Polygon -16777216 true false 150 168 90 184 62 210 47 232 67 244 90 220 109 205 150 198 192 205 210 220 227 242 251 229 236 206 212 183

fish
false
0
Polygon -1 true false 44 131 21 87 15 86 0 120 15 150 0 180 13 214 20 212 45 166
Polygon -1 true false 135 195 119 235 95 218 76 210 46 204 60 165
Polygon -1 true false 75 45 83 77 71 103 86 114 166 78 135 60
Polygon -7500403 true true 30 136 151 77 226 81 280 119 292 146 292 160 287 170 270 195 195 210 151 212 30 166
Circle -16777216 true false 215 106 30

flag
false
0
Rectangle -7500403 true true 60 15 75 300
Polygon -7500403 true true 90 150 270 90 90 30
Line -7500403 true 75 135 90 135
Line -7500403 true 75 45 90 45

flower
false
0
Polygon -10899396 true false 135 120 165 165 180 210 180 240 150 300 165 300 195 240 195 195 165 135
Circle -7500403 true true 85 132 38
Circle -7500403 true true 130 147 38
Circle -7500403 true true 192 85 38
Circle -7500403 true true 85 40 38
Circle -7500403 true true 177 40 38
Circle -7500403 true true 177 132 38
Circle -7500403 true true 70 85 38
Circle -7500403 true true 130 25 38
Circle -7500403 true true 96 51 108
Circle -16777216 true false 113 68 74
Polygon -10899396 true false 189 233 219 188 249 173 279 188 234 218
Polygon -10899396 true false 180 255 150 210 105 210 75 240 135 240

house
false
0
Rectangle -7500403 true true 45 120 255 285
Rectangle -16777216 true false 120 210 180 285
Polygon -7500403 true true 15 120 150 15 285 120
Line -16777216 false 30 120 270 120

leaf
false
0
Polygon -7500403 true true 150 210 135 195 120 210 60 210 30 195 60 180 60 165 15 135 30 120 15 105 40 104 45 90 60 90 90 105 105 120 120 120 105 60 120 60 135 30 150 15 165 30 180 60 195 60 180 120 195 120 210 105 240 90 255 90 263 104 285 105 270 120 285 135 240 165 240 180 270 195 240 210 180 210 165 195
Polygon -7500403 true true 135 195 135 240 120 255 105 255 105 285 135 285 165 240 165 195

line
true
0
Line -7500403 true 150 0 150 300

line half
true
0
Line -7500403 true 150 0 150 150

pentagon
false
0
Polygon -7500403 true true 150 15 15 120 60 285 240 285 285 120

person
false
0
Circle -7500403 true true 110 5 80
Polygon -7500403 true true 105 90 120 195 90 285 105 300 135 300 150 225 165 300 195 300 210 285 180 195 195 90
Rectangle -7500403 true true 127 79 172 94
Polygon -7500403 true true 195 90 240 150 225 180 165 105
Polygon -7500403 true true 105 90 60 150 75 180 135 105

plant
false
0
Rectangle -7500403 true true 135 90 165 300
Polygon -7500403 true true 135 255 90 210 45 195 75 255 135 285
Polygon -7500403 true true 165 255 210 210 255 195 225 255 165 285
Polygon -7500403 true true 135 180 90 135 45 120 75 180 135 210
Polygon -7500403 true true 165 180 165 210 225 180 255 120 210 135
Polygon -7500403 true true 135 105 90 60 45 45 75 105 135 135
Polygon -7500403 true true 165 105 165 135 225 105 255 45 210 60
Polygon -7500403 true true 135 90 120 45 150 15 180 45 165 90

sheep
false
15
Circle -1 true true 203 65 88
Circle -1 true true 70 65 162
Circle -1 true true 150 105 120
Polygon -7500403 true false 218 120 240 165 255 165 278 120
Circle -7500403 true false 214 72 67
Rectangle -1 true true 164 223 179 298
Polygon -1 true true 45 285 30 285 30 240 15 195 45 210
Circle -1 true true 3 83 150
Rectangle -1 true true 65 221 80 296
Polygon -1 true true 195 285 210 285 210 240 240 210 195 210
Polygon -7500403 true false 276 85 285 105 302 99 294 83
Polygon -7500403 true false 219 85 210 105 193 99 201 83

square
false
0
Rectangle -7500403 true true 30 30 270 270

square 2
false
0
Rectangle -7500403 true true 30 30 270 270
Rectangle -16777216 true false 60 60 240 240

star
false
0
Polygon -7500403 true true 151 1 185 108 298 108 207 175 242 282 151 216 59 282 94 175 3 108 116 108

target
false
0
Circle -7500403 true true 0 0 300
Circle -16777216 true false 30 30 240
Circle -7500403 true true 60 60 180
Circle -16777216 true false 90 90 120
Circle -7500403 true true 120 120 60

tree
false
0
Circle -7500403 true true 118 3 94
Rectangle -6459832 true false 120 195 180 300
Circle -7500403 true true 65 21 108
Circle -7500403 true true 116 41 127
Circle -7500403 true true 45 90 120
Circle -7500403 true true 104 74 152

triangle
false
0
Polygon -7500403 true true 150 30 15 255 285 255

triangle 2
false
0
Polygon -7500403 true true 150 30 15 255 285 255
Polygon -16777216 true false 151 99 225 223 75 224

truck
false
0
Rectangle -7500403 true true 4 45 195 187
Polygon -7500403 true true 296 193 296 150 259 134 244 104 208 104 207 194
Rectangle -1 true false 195 60 195 105
Polygon -16777216 true false 238 112 252 141 219 141 218 112
Circle -16777216 true false 234 174 42
Rectangle -7500403 true true 181 185 214 194
Circle -16777216 true false 144 174 42
Circle -16777216 true false 24 174 42
Circle -7500403 false true 24 174 42
Circle -7500403 false true 144 174 42
Circle -7500403 false true 234 174 42

turtle
true
0
Polygon -10899396 true false 215 204 240 233 246 254 228 266 215 252 193 210
Polygon -10899396 true false 195 90 225 75 245 75 260 89 269 108 261 124 240 105 225 105 210 105
Polygon -10899396 true false 105 90 75 75 55 75 40 89 31 108 39 124 60 105 75 105 90 105
Polygon -10899396 true false 132 85 134 64 107 51 108 17 150 2 192 18 192 52 169 65 172 87
Polygon -10899396 true false 85 204 60 233 54 254 72 266 85 252 107 210
Polygon -7500403 true true 119 75 179 75 209 101 224 135 220 225 175 261 128 261 81 224 74 135 88 99

wheel
false
0
Circle -7500403 true true 3 3 294
Circle -16777216 true false 30 30 240
Line -7500403 true 150 285 150 15
Line -7500403 true 15 150 285 150
Circle -7500403 true true 120 120 60
Line -7500403 true 216 40 79 269
Line -7500403 true 40 84 269 221
Line -7500403 true 40 216 269 79
Line -7500403 true 84 40 221 269

wolf
false
0
Polygon -16777216 true false 253 133 245 131 245 133
Polygon -7500403 true true 2 194 13 197 30 191 38 193 38 205 20 226 20 257 27 265 38 266 40 260 31 253 31 230 60 206 68 198 75 209 66 228 65 243 82 261 84 268 100 267 103 261 77 239 79 231 100 207 98 196 119 201 143 202 160 195 166 210 172 213 173 238 167 251 160 248 154 265 169 264 178 247 186 240 198 260 200 271 217 271 219 262 207 258 195 230 192 198 210 184 227 164 242 144 259 145 284 151 277 141 293 140 299 134 297 127 273 119 270 105
Polygon -7500403 true true -1 195 14 180 36 166 40 153 53 140 82 131 134 133 159 126 188 115 227 108 236 102 238 98 268 86 269 92 281 87 269 103 269 113

x
false
0
Polygon -7500403 true true 270 75 225 30 30 225 75 270
Polygon -7500403 true true 30 75 75 30 270 225 225 270
@#$#@#$#@
NetLogo 6.2.2
@#$#@#$#@
@#$#@#$#@
@#$#@#$#@
<experiments>
  <experiment name="experiment" repetitions="1" runMetricsEveryStep="true">
    <setup>setup</setup>
    <go>go</go>
    <metric>count turtles</metric>
    <enumeratedValueSet variable="resistant_rate">
      <value value="0.33"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="has_sympton_ratio">
      <value value="0.72"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="network-k">
      <value value="3"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="cost_test">
      <value value="6"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="test_freq">
      <value value="11"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="population">
      <value value="500"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="infected_rate">
      <value value="0.62"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="test_contact?">
      <value value="true"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="quarantine_positive?">
      <value value="true"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="lockdown?">
      <value value="false"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="test_all?">
      <value value="false"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="quarantine_sympton?">
      <value value="false"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="recovery_rate">
      <value value="0.35"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="quarantine_period_standard">
      <value value="14"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="num_of_initial_infected">
      <value value="5"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="mean_infectious_period">
      <value value="9"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="cost_quarantine">
      <value value="3"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="mean_latent_period">
      <value value="6"/>
    </enumeratedValueSet>
  </experiment>
  <experiment name="experiment" repetitions="2" runMetricsEveryStep="false">
    <setup>setup</setup>
    <go>go</go>
    <metric>ticks</metric>
    <metric>total_cost</metric>
    <enumeratedValueSet variable="resistant_rate">
      <value value="0.33"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="has_sympton_ratio">
      <value value="0.72"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="network-k">
      <value value="3"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="cost_test">
      <value value="6"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="test_freq">
      <value value="11"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="population">
      <value value="500"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="infected_rate">
      <value value="0.62"/>
      <value value="0.1"/>
      <value value="0.3"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="test_contact?">
      <value value="true"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="quarantine_positive?">
      <value value="true"/>
      <value value="false"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="lockdown?">
      <value value="false"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="test_all?">
      <value value="false"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="quarantine_sympton?">
      <value value="false"/>
      <value value="true"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="recovery_rate">
      <value value="0.35"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="quarantine_period_standard">
      <value value="14"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="num_of_initial_infected">
      <value value="5"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="mean_infectious_period">
      <value value="9"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="cost_quarantine">
      <value value="3"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="mean_latent_period">
      <value value="6"/>
    </enumeratedValueSet>
  </experiment>
</experiments>
@#$#@#$#@
@#$#@#$#@
default
0.0
-0.2 0 0.0 1.0
0.0 1 1.0 0.0
0.2 0 0.0 1.0
link direction
true
0
Line -7500403 true 150 150 90 180
Line -7500403 true 150 150 210 180
@#$#@#$#@
0
@#$#@#$#@
