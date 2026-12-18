-- d8-loadscreen: Day8 default resource and the reference example for HTML loading screens
name 'd8-loadscreen'
version '0.4.1'
author 'Steel Hull Studio'
description 'Loading screen with the server name, progress and tips (HTML)'

loadscreen_default 'off'            -- switch the built-in Day8 loading screen off...
loadscreen 'html/index.html'        -- ...and show this page instead
loadscreen_manual_shutdown 'no'     -- 'yes': the page closes itself with Day8.shutdown()
files { 'html/**' }
