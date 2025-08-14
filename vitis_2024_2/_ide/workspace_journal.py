# 2025-08-14T14:04:41.896333
import vitis

client = vitis.create_client()
client.set_workspace(path="vitis_2024_2")

platform = client.get_component(name="platform_piezo_button_final")
status = platform.build()

comp = client.get_component(name="app_piezo_button_final")
status = comp.clean()

status = platform.build()

comp.build()

status = comp.clean()

vitis.dispose()

