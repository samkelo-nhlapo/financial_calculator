# Financial Calculator  

Ever wonder where your money goes each month? This Flutter app is a simple tool to help you get a clearer picture of your finances. Track your income, expenses, and savings to see exactly what you have left over to spend or save.

This isn't just a prototype! It's built with a solid foundation, so it's ready for prime time. We've included things like theme management, localization, and a way to save your data right on your device.

![Application Screenshot](https://i.imgur.com/uJ8L7rR.png)
*(Just a heads up, this is a placeholder image. Feel free to swap it out with a real screenshot of the app!)*

## ✨ What it can do

*   **See the big picture**: Add, edit, and remove your monthly income, expenses, and savings.
*   **Know your spending money**: Get a real-time calculation of your disposable income.
*   **An interface that just works**: A clean, card-based design that's easy on the eyes.
*   **Your data is yours**: Everything is saved locally on your device, so you don't have to worry about your data leaving your phone.
*   **Light or Dark? You choose!**: Switch between light and dark modes, and the app will remember your choice.
*   **Share your summary**: Easily share a text summary of your finances with other people.
*   **Oops, I didn't mean to delete that!**: Deleted items go to a history screen, where you can bring them back or get rid of them for good.
*   **Ready for the world**: All the text in the app is in one place, so it's easy to translate into other languages.
*   **Built for maintenance**: The project includes tests, CI, and Sentry support for safer changes over time.

## 🚀 How it's built

This project started as a single file and has grown up! It's now a well-structured app with a clean architecture. This makes it easy to understand, maintain, and add new features to.

## 🧰 Development

### Run locally

```bash
flutter pub get
flutter run
```

### Quality checks

```bash
flutter analyze
flutter test
```

### Error reporting

Sentry is configured through `--dart-define` so credentials do not need to live in source:

```bash
flutter run --dart-define=SENTRY_DSN=your_dsn_here
```

Optional tracing sample rate:

```bash
flutter run \
  --dart-define=SENTRY_DSN=your_dsn_here \
  --dart-define=SENTRY_TRACES_SAMPLE_RATE=0.2
```

## 📝 Project Tracking

Ongoing technical changes are tracked in [PROJECT_CHANGES.md](PROJECT_CHANGES.md).
