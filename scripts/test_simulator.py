#!/usr/bin/env python3
"""Run session or app tests on an owned, temporary iOS Simulator."""
import argparse
import json
from pathlib import Path
import re
import subprocess
import uuid

ROOT = Path(__file__).resolve().parent.parent
CI_RUNTIME = '27.2'
FAMILIES = ('iPhone', 'iPad')


def run(*args, capture=False):
    return subprocess.run(args, cwd=ROOT, check=True, text=True,
                          stdout=subprocess.PIPE if capture else None).stdout


class MissingCompatiblePair(SystemExit):
    pass


def choose_pair(runtimes, device_types, version=CI_RUNTIME, family=None):
    installed = {item['identifier'] for item in device_types}
    families = (family,) if family else FAMILIES
    pairs = []
    for runtime in runtimes:
        identifier = runtime.get('identifier', '')
        if not (runtime.get('isAvailable') is True and runtime.get('version') == version and runtime.get('platform') == 'iOS' and '.iOS-' in identifier):
            continue
        for device in runtime.get('supportedDeviceTypes', []):
            device_id = device.get('identifier')
            if device_id in installed and device.get('productFamily') in families:
                pairs.append((identifier, device_id))
    if not pairs:
        raise MissingCompatiblePair(f'No compatible installed {"/".join(families)} device type and available iOS {version} runtime.')
    return min(pairs, key=lambda pair: (pair[1] != 'com.apple.CoreSimulator.SimDeviceType.iPhone-17', pair))


def inventory(kind):
    value = json.loads(run('xcrun', 'simctl', 'list', kind, '--json', capture=True))
    if not isinstance(value, dict) or not isinstance(value.get(kind), list) or any(not isinstance(item, dict) for item in value[kind]):
        raise ValueError('Simulator inventory must contain an object list for ' + kind)
    return value[kind]


def installed_pair(version=CI_RUNTIME, family=None):
    return choose_pair(inventory('runtimes'), inventory('devicetypes'), version, family)


def ensure_runtime():
    try:
        pair = installed_pair()
    except MissingCompatiblePair:
        run('xcodebuild', '-downloadPlatform', 'iOS', '-buildVersion', CI_RUNTIME, '-architectureVariant', 'arm64')
        pair = installed_pair()
    print('Required Simulator pair is available:', *pair, flush=True)
    return pair


def run_project_tests(device, project, scheme, derived_data):
    run('xcodebuild', '-project', project, '-scheme', scheme, '-configuration', 'Debug',
        '-onlyUsePackageVersionsFromResolvedFile',
        '-destination', 'platform=iOS Simulator,id=' + device, '-parallel-testing-enabled', 'NO',
        '-derivedDataPath', derived_data,
        'CODE_SIGNING_ALLOWED=YES', 'CODE_SIGN_IDENTITY=-', 'DEVELOPMENT_TEAM=', 'test')


def main(version=CI_RUNTIME, family=None, suite='session'):
    runtime, device_type = installed_pair(version, family)
    print('Testing compatible Simulator pair:', runtime, device_type, flush=True)
    device = str(uuid.UUID(run('xcrun', 'simctl', 'create', 'Sauna-Session-Tests-' + str(uuid.uuid4()),
                               device_type, runtime, capture=True).strip())).upper()
    try:
        run('xcrun', 'simctl', 'boot', device)
        run('xcrun', 'simctl', 'bootstatus', device, '-b')
        if suite in ('session', 'both'):
            run_project_tests(device, 'Tests/SessionSimulatorHarness/SessionSimulatorHarness.xcodeproj',
                              'SessionSimulatorHarness', '.build/SimulatorDerivedData')
        if suite in ('app', 'both'):
            run_project_tests(device, 'App/SaunaStudio.xcodeproj', 'SaunaStudio', '.build/AppDerivedData')
    finally:
        # Shared devices belong to the developer; only this invocation's device may be removed.
        subprocess.run(['xcrun', 'simctl', 'shutdown', device], cwd=ROOT, check=False)
        run('xcrun', 'simctl', 'delete', device)
        print('Deleted owned Simulator:', device, flush=True)


def cli(argv=None):
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--ensure-runtime', action='store_true', help='Install the required runtime only when no compatible pair is available')
    parser.add_argument('--runtime', help='Exact installed iOS version (default 27.2)')
    parser.add_argument('--family', choices=FAMILIES, help='Require a specific device family')
    parser.add_argument('--suite', choices=('session', 'app', 'both'), help='Tests to run (default session)')
    args = parser.parse_args(argv)
    if args.ensure_runtime:
        if any(value is not None for value in (args.runtime, args.family, args.suite)):
            parser.error('--ensure-runtime runs alone and only provisions the CI runtime')
        ensure_runtime()
        return
    if args.runtime is not None and (not re.fullmatch(r'[0-9]+\.[0-9]+(?:\.[0-9]+)?', args.runtime)
                                     or tuple(map(int, args.runtime.split('.'))) < (27, 2)):
        parser.error('--runtime requires an installed iOS version of 27.2 or later')
    main(args.runtime or CI_RUNTIME, args.family, args.suite or 'session')


if __name__ == '__main__':
    cli()
