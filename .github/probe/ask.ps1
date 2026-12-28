# How the layers lie in COLR of the emoji font of Windows: colr.py.
mkdir out -Force | Out-Null
python -I "$PSScriptRoot\colr.py" C:\Windows\Fonts\seguiemj.ttf 2>&1 | Tee-Object out/said.txt
exit 0
