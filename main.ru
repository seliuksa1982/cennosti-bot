import telebot
import os
import datetime

TOKEN = os.getenv('TOKEN')
ADMIN_ID = int(os.getenv('ADMIN_ID', '0'))

bot = telebot.TeleBot(TOKEN)

VALUES = [
    "Поддержка", "Внутренний рост", "Радость", "Уважение",
    "Взаимопонимание", "Экстаз(Эйфория от чего либо)", "Вызов",
    "Любовь", "Творчество", "Красота", "Притягательность",
    "Духовное единство", "Свобода", "Честность"
]

@bot.message_handler(commands=['start'])
def send_welcome(message):
    text = "👋 Привет!\n\nРасставь 14 ценностей от **1** (самое важное) до **14**.\n\nСписок:\n" + "\n".join([f"{i+1}. {v}" for i, v in enumerate(VALUES)]) + "\n\nОтправь одним сообщением 14 чисел через пробел.\nПример: `5 12 1 14 3 7 8 2 9 10 11 13 4 6`"
    bot.send_message(message.chat.id, text, parse_mode='Markdown')

@bot.message_handler(commands=['myid'])
def send_my_id(message):
    bot.send_message(message.chat.id, f"🔑 Твой chat ID: `{message.chat.id}`\nСкопируй это число!")

@bot.message_handler(func=lambda m: True)
def handle_ranking(message):
    if message.chat.id == ADMIN_ID: return

    try:
        text = message.text.replace(',', ' ').strip()
        ranks = list(map(int, text.split()))
        if len(ranks) != 14 or sorted(ranks) != list(range(1,15)):
            raise ValueError("Нужно ровно 14 уникальных чисел от 1 до 14!")

        result = "📊 **Новый результат!**\n\n" \
                 f"👤 @{message.from_user.username or 'без_имени'} (ID: {message.from_user.id})\n" \
                 f"📅 {datetime.datetime.now().strftime('%d.%m.%Y %H:%M')}\n\n"
        for i, val in enumerate(VALUES):
            result += f"• {val} → **{ranks[i]}**\n"

        bot.send_message(ADMIN_ID, result, parse_mode='Markdown')
        bot.send_message(message.chat.id, "✅ Спасибо! Результат отправлен создателю.")

    except Exception as e:
        bot.send_message(message.chat.id, f"❌ Ошибка: {str(e)}\nПопробуй ещё раз по примеру.")

print("🤖 Бот запущен на Bothost!")
bot.polling(none_stop=True)