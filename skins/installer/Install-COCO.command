#!/bin/sh
set -eu

installer_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
target_dir="$HOME/Library/Application Support/kuro-cat-pet"

/usr/bin/osascript -l JavaScript - "$installer_dir/../COCO.json" "$target_dir" <<'JXA'
ObjC.import('Foundation');

function readSkinList(path) {
    var contents = $.NSString.stringWithContentsOfFileEncodingError(
        path, $.NSUTF8StringEncoding, null
    );
    var text = ObjC.unwrap(contents);
    if (typeof text !== 'string') {
        throw new Error('Cannot read ' + path);
    }
    var list;
    try {
        list = JSON.parse(text.replace(/^\uFEFF/, ''));
    } catch (error) {
        throw new Error('Invalid JSON in ' + path + ': ' + error.message);
    }
    if (!Array.isArray(list) || !list.every(function (skin) {
        return skin && typeof skin.id === 'string' && typeof skin.name === 'string' &&
            typeof skin.furColor === 'string' && typeof skin.eyeColorTop === 'string';
    })) {
        throw new Error('Expected a JSON array of skin records in ' + path);
    }
    return list;
}

function run(args) {
    var payload = readSkinList(args[0]);
    if (payload.length !== 1 || payload[0].id !== 'my-calico' || payload[0].name !== 'COCO') {
        throw new Error('Invalid COCO skin in ' + args[0]);
    }
    var directory = args[1];
    var target = directory + '/cats.json';
    var fs = $.NSFileManager.defaultManager;
    var existing = fs.fileExistsAtPath(target) ? readSkinList(target) : [];
    var updated = existing.filter(function (skin) {
        return skin.id !== payload[0].id;
    }).concat(payload);

    if (!fs.createDirectoryAtPathWithIntermediateDirectoriesAttributesError(directory, true, null, null)) {
        throw new Error('Cannot create ' + directory);
    }
    var json = $(JSON.stringify(updated, null, 2) + '\n');
    if (!json.writeToFileAtomicallyEncodingError(target, true, $.NSUTF8StringEncoding, null)) {
        throw new Error('Cannot write ' + target);
    }
    return 'COCO installed. Choose COCO from the KuroCat skin menu.';
}
JXA
