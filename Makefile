run:
	fvm flutter run --dart-define-from-file=env.development.json

clean:
	fvm flutter clean

package:
	fvm flutter pub get

release:
	fvm flutter build apk --release --no-tree-shake-icons

bundle:
	fvm flutter build appbundle --no-tree-shake-icons

generate:
	fvm flutter pub run build_runner build --delete-conflicting-outputs
	