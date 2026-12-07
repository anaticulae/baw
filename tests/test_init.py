#==============================================================================
# C O P Y R I G H T
#------------------------------------------------------------------------------
# Copyright (c) 2019-2023 by Helmut Konrad Schewe. All rights reserved.
# This file is property of Helmut Konrad Schewe. Any unauthorized copy,
# use or distribution is an offensive act against international law and may
# be prosecuted under federal law. Its content is company confidential.
#==============================================================================

import os

import pytest
import utilo

import tests


@tests.nightly
def test_init_project_in_empty_folder(project_example):
    """Run init in empty folder.

    Intitialize project and check that documentation is generated.
    """
    index = project_example.join('docs/index.rst')
    assert os.path.exists(index)


def test_init_license(project_example):
    index = project_example.join('LICENSE')
    assert os.path.exists(index)
    content = utilo.file_read(index)
    assert len(content) > 500
    assert 'MIT License' in content


@tests.hasbaw
@tests.hasgit
@tests.longrun
def test_escaping_single_collon(monkeypatch, testdir, tmp_path):
    """Generate project with ' in name and test install"""
    tests.baaw('init xcd "I\'ts magic"', monkeypatch)
    tests.assert_run(
        f'pip install --editable . --target {tmp_path}',
        cwd=testdir.tmpdir,
    ).__enter__()


@pytest.mark.parametrize('cmd', [
    'init myroject "This is a beautyful project"',
    'init myroject "This is a beautyful project" --cmdline',
])
@tests.hasbaw
@tests.hasgit
@tests.longrun
@pytest.mark.usefixtures('testdir')
def test_run_complex_cmd(monkeypatch, cmd):
    """run help and version and format cmd to reach basic test coverage"""
    tests.baaw(cmd, monkeypatch)


@tests.hasbaw
@tests.hasgit
def test_init_simple_data(testdir, monkeypatch):
    cmd = 'init wasd "bla bla bal" --type=data'
    tests.baaw(cmd, monkeypatch)
    content = utilo.file_read(utilo.join(testdir.tmpdir, 'VERSION'))
    assert '0.0.0' in content, content
