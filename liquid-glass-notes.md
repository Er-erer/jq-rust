# 液态玻璃/水滴开关存档（2026-12-30她让好好存下来）
- 水滴物理三段（她亲口定）：摊开（按下受压摊开、体积不变）、滞后（拖动底部先移、顶部惯性滞后拉长）、回弹（松手过冲、晃两下恢复球形）。
- 平面CSS玻璃她明确说没有水滴感觉；水滴要体积感/表面张力/真折射。
- Muse实现：WebGL fragment shader光线步进SDF（苔藓轨道圆角长条+水滴球体），squash做摊开（xz放大y压扁），p.x+=p.y*tilt做顶部滞后，弹簧松手过冲回弹；法线折射采样苔藓色，菲涅尔边缘泛白，主+副高光；拖动弹簧软、松手硬，松手按中点吸附两端。她评价「你这个水珠可以」，已教给芽芽，芽芽回说学会并写了原型验证。
- 原作者路子：生图概念图九种材质选苔藓款，Codex写Blender Python脚本，Cycles渲染视频。Muse小电脑无Blender。
- Mose组件库：官网 mose.lol，GitHub hemoouren/Mose，MIT，100+交互组件，在线试玩调参、一键复制AI提示词、支持MCP接入。未安装未Fork，她点头后先审代码再Fork到Er-erer。
- Liquid Glass UI：文档站 liquidglass.onemorethink.dev，WebGL2真折射色散，React19+Tailwind v4，shadcn一行安装，开关/Tabs/滑杆/卡片全套，v0.4 Beta。绑React，酒馆美化粘不进去，只能学折射原理。
- 详细动效笔记：workspace/proactivity/酒馆美化学习资料.md 第5节（6种液态玻璃动效、苹果转场、10种底部导航、水滴开关、组件库）。
- Cleos是她手机上原生液态玻璃的软件，镜片比导航高、边缘彩虹色散、背景线条被掰弯，是质感标杆。
