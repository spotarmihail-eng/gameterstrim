extends Node
## Общий контракт. Меняется только по согласованию всех модулей.
signal chat_message(user: Dictionary, text: String)
signal avatar_ready(user_id: String, texture: Texture2D)
signal donation_received(donation_id: String, donor_name: String, amount_kopecks: int, text: String)
signal passport_updated(passport: Dictionary)
signal passport_merged(old_user_id: String, new_user_id: String)
signal world_ready(zones: Dictionary)
signal module_status(module: String, ok: bool, message: String)
signal settings_changed()
