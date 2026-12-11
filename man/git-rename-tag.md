git-rename-tag(1) -- Rename a tag
=================================

## SYNOPSIS

`git rename-tag` &lt;old-tag-name&gt; &lt;new-tag-name&gt;

## DESCRIPTION

  Rename a tag locally and on `origin`. The old tag is kept if the new tag cannot be created or pushed.

## OPTIONS

  &lt;old-tag-name&gt;

  The name of the tag you want to rename.

  &lt;new-tag-name&gt;

  The new name of the tag.

## EXAMPLES

    $ git tag test
    $ git push --tags
    Total 0 (delta 0), reused 0 (delta 0)
    To git@myserver.com:myuser/myrepository.git
     * [new tag]         test -> test
    $ git tag
    test
    $ git rename-tag test test2
    Total 0 (delta 0), reused 0 (delta 0)
    To git@myserver.com:myuser/myrepository.git
     * [new tag]         test2 -> test2
    remote: warning: Deleting a non-existent ref.
    To git@myserver.com:myuser/myrepository.git
     - [deleted]         refs/tags/test
    Deleted tag 'test' (was 1111111)
    $ git tag
    test2

## AUTHOR

Written by Jesús Espino &lt;<jespinog@gmail.com>&gt;

## REPORTING BUGS

&lt;<https://github.com/tj/git-extras/issues>&gt;

## SEE ALSO

&lt;<https://github.com/tj/git-extras>&gt;
