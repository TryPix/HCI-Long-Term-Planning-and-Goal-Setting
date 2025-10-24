![image](https://github.com/user-attachments/assets/11765ae4-a78b-4bef-b977-44a0c5c044e2)# Code build and run instructions
    
The application was built with the Flutter SDK, which allows for significant flexibility in platform choice. Nevertheless, some platforms were tested more thoroughly than others. Our app primarly targets mobile devices, so some layout problems in different formats should be expected.

We describe below the different methods of building and running the app, ordering by how much effort is required to setup all the dependencies.


## Android physical device (easy)

Requirements:
- An Android device

Simply download the APK file located [here](hi_fidelity_prototype/build/app/outputs/flutter-apk/app-release.apk). 

You might need to change some settings on your device to allow for unknown applications. If so, please follow the instructions [here](https://www.lifewire.com/install-apk-on-android-4177185).

## Web (easy)

Requirements:
- Flutter SDK
- Chrome (other web browsers may also work, but we have not tested them)
- PC or Mac

Please follow the instructions [here](https://docs.flutter.dev/get-started/install) to download the Flutter SDK on your device of choice. Once that is done, simply execute the following two commands in ther terminal (on Windows the path uses \ insetad):

```bash
cd code/hi_fidelity_prototype
flutter run
```

And then make sure to choose web with the correct number.

The build can take quite a long to compile and launch (5-10min).

## Android Emulator (medium)

Requirements:
- PC or Mac
- Visual Studio Code
- Flutter SDK
- Android Studio Ladybug

1. Download Visual Studio Code.
   
2. In Visual Studio Code navigate to extensions and donwload the "Flutter" extension.
 
3. In Visual Studio Code navigate to the folder you downloaded or cloned our porject into.
   
4. If you haven't installed the Flutter SDK yet, there should pop up an error message at the bottom right. Click on "Download SDK", navigate (and create the folders if they dont yet exist) to C:\dev\flutter and click "Clone Flutter" (note that git most likely has to be installed for this to work).

5. Download Android Studio Ladybug: https://developer.android.com/studio?hl=de

6. Install Anddoir Studio Ladybug and open it up. Click on "More Actions" and select "SDK Manager". Select your wished SDK (f.e. "Android 15.0 ("VanillaIceCream")") and click on "OK", this will install the Andoird SDK.

9. When this is finished, go back to Visual Studio Code and in your project press "ctrl + shift + P" / "cmd + shift + P", the Command Pallette will open up. There type in "flutter", and press on "Flutter: Run Flutter Doctor".

10. Now at the bottom right, a field should appear with name "Windows (windows-x64)". Click it and at the top select your Android Emulator of choice. Now wait until it started up.

11. Right click on the folder "hi_fidelity_prototype" and open in integrated terminal. There run "flutter pub get".

12. After it has finished run the command "flutter run". You might have to choose your Android Emulator in the terminal with the correct number. And now you should be good to go. Enjoy!


## iOS Simulator (advanced)

Requirements:
- Flutter SDK
- MacOS device
- Homebrew
- XCode

This process is complex and only possible on MacOS, and only recommended to users who are familiar with the CLI.

1. Download the Flutter SDK.
2. Install  [Xcode](https://apps.apple.com/us/app/xcode/id497799835?mt=12)
3. Download [Homebrew](https://brew.sh/): 

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

4. Navigate to the correct folder:

```bash
cd code/hi_fidelity_prototype
```

5. Install [Cocaopods](https://cocoapods.org/). Due to MacOS having an older incompatible version of Ruby installed, you need to go through some hoops to get Cocoapods working:

- Install `rbenv`:
```bash
brew install rbenv
```
- Install ruby 3.1.6:
```bash
rbenv install 3.1.6
```
- Set ruby version globally: 
```bash
rbenv global 3.1.6
```
- Verify if expected ruby version is set globally (if it displays ```ruby 3.1.6p260 (2024-05-29 revision a777087be6 [arm64-darwin23])```). If it is, skip to the final step:
```bash
ruby -v
```
- If not, open your shell initialization file:
```bash
nano ~/. zshrc
```
- Paste the following line at the end of the file.
```bash
if which rbenv › /dev/null; then eval "$(rbenv init -)"; fi
```
- Save the file and then reload your shell configuration:
```bash
source ~/zshrc
```
- Check if the ruby version is now correct:
```bash
ruby -v
```

- Install cocoapods:
```bash
gem install cocoapods
```

6. Configure iOS development and sign the XCode license:
```bash
sudo sh -c 'xcode-select -s /Applications/Xcode.app/Contents/Developer && xcodebuild -runFirstLaunch'
sudo xcodebuild -license
```

7. Install and start the iOS simulator:
```bash
xcodebuild -downloadPlatform iOS
open -a Simulator
```

8. Finally, run the app, selecting the correct platform:
```bash
flutter run
```

