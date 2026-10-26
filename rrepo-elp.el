;;; rrepo-elp.el --- Rrepo functions to make elps.  -*- lexical-binding: t  -*-

;; Author: Erica Lina Qi (Zenie) <EricaLinaQi@posteo.com>
;; Copyright (C) 2025 Erica Lina Qi <EricaLinaQi@posteo.com>
;;
;; Package-Requires: ((emacs "29.1")(f "0.0")(elpa-deploy "0.0")(org "0.0")(elisp-lint "0.0")(package-lint "0.0")(package-build "4.0.0"))
;; Keywords: git tools vc
;; URL: https://codeberg.org/ZeniesQis/rrepo-elp.git
;; Version: 0.13
;; SPDX-License-Identifier: GPL-3.0-or-later
;; Separator: -

;; This program is free software; you can redistribute it and/or modify
;; it under the terms of the GNU General Public License as published by
;; the Free Software Foundation, either version 3 of the License, or
;; (at your option) any later version.

;; This program is distributed in the hope that it will be useful,
;; but WITHOUT ANY WARRANTY; without even the implied warranty of
;; MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
;; GNU General Public License for more details.

;; You should have received a copy of the GNU General Public License
;; along with this program.  If not, see <https://www.gnu.org/licenses/>.

;;; Commentary:

;; Provides a way to prepare and deploy your repo to an Emacs Lisp
;; Package Archive. Lint and byte-compile your entire project
;; in a pure Emacs environment. Make a .texi doc file, a Melpa recipe, or deploy
;; directly to a local elpa that you keep publicly or privately.
;;
;; Introduction:
;;
;; There are a few functions specifically related to `elp' type repositories.
;; These are common actions if you are creating Emacs packages for an ELPA.
;; Some of the functions are not limited to `elp' repositories, but are most
;; likely to be used there.  All three functions are available under 'P' in
;; the rrepo-installed-mode. The best part is that it is no longer necessary
;; to remember how to do each of these things, or doing the little steps
;; necessary to do them.

;; The `rrepo-elp-batch-compile' function searches all the el files in the repository
;; to accumulate a Packages-required list. It then uses that list to create
;; and invoke an Emacs instance with just those packages installed where it
;; can then compile your entire package. This is an extreme way of checking
;; that you have not missed a required package or that your programming
;; environment is not fulfilling some need in your package.

;; This function was a small pain point for my workflow. The
;; function `rrepo-elp-readme->pkg-texi-cmd' is to convert the README.org of a
;; project into a .texi file and rename it to the basename of the
;; repository's URL. It's not a lot, but remembering and doing it
;; manually after every doc update is tedious. This is an easy way
;; to provide an Emacs info manual for your package which seems to
;; be increasing in popularity.
;;
;; If you want to apply to Melpa the function you will need is
;; `rrepo-elp-create-recipe-cmd'. This function is modeled after
;; `package-build-create-recipe' which is not particularly flexible or
;; friendly in it's use or the parameters it has.
;; `rrepo-elp-create-recipe-cmd' will use all the information it has to
;; create a fully formed recipe which in addition to doing the usual
;; recipe-mode buffer will write a .recipe file to the repository named
;; after the basename of the repository. This file can be easily copied
;; to your Melpa fork for your pull-request.

;; If you would like to deploy your package in your own ELPA, then all you
;; need is the `rrepo-elp-deploy' function. This is provided by the elpa-deploy
;; package. There is a variable, `rrepo-elp-path' which should
;; be set to where your archive is. Rrepo takes care of the rest.

;;; Code:

(defvar rrepo-elp-path "~/play/local-elpa"
  "The path to your local Emacs Lisp Package Archive.")

(defvar rrepo-elp-pre-deploy-hook nil
  "Hooks to run before executing a deployment.")

(defvar rrepo-elp-recipe-path (expand-file-name "elpa/recipes"
                                                user-emacs-directory)
  "The path to where elpa recipes will be built and installed from.
elpa/recipes is the usual place, so that packages are installed
into your elpa directory. Expanded from `emacs-user-directory'")

(defvar rrepo-elp-test-directory "emacs-batch-compile"
  "The test directory for running clean byte compiles on repositories.
This directory will be placed under the `rrepo-home' directory.

It will be created and destroyed as needed in order to create a clean
Emacs environment with only the packages required by the Emacs Lisp
repository. This will only exis/dept to run a `batch-byte-compile' on the
Emacs Lisp files in the repository.")

(defvar rrepo-elp-batch-lint-args "--no-indent"
  "This is the value applied to the 3rd position of the
batch-elisp-lint-command-format below.")

(defvar rrepo-elp-batch-package-lint-args ""
  "This is the value applied to the 3rd position of the
batch-elisp-lint-command-format below.")

(defvar rrepo-elp-batch-compile-args ""
  "This is the value applied to the 3rd position of the
format-strings below.")

(defvar rrepo-elp-batch-compile-command-format
  "emacs --init-directory=%s -q --no-site-file -batch\
 -l %s -f batch-byte-compile %s %s"
  "An Emacs command to run to batch compile on the el files in a project.
It requires three arguments, the init-directory, a file to load and a
list of expanded file names. The `rrepo-elp-test-directory' is created for a
place where this command can be targeted.")

(defvar rrepo-elp-batch-elisp-lint-command-format
  "emacs --init-directory=%s -q --no-site-file -batch\
 -l %s -f elisp-lint-files-batch %s %s"
  "A n Emacs command to run elisp-lint-files in batch on the el files in a project.
It requires four arguments, the init-directory, a file to load, arguments, and a
list of expanded file names. Arguments should be a string of arguments for
the elisp-lint-files-batch function, such as \"--no-indent\".
The variable `rrepo-elp-lint-files-batch-args' is used in this position.
The `rrepo-elp-test-directory' is created for a
place where this command can be targeted.")

(defvar rrepo-elp-batch-package-lint-command-format
  "emacs --init-directory=%s -q --no-site-file -batch\
 -l %s -f package-batch-lint-and-exit %s %s"
  "An Emacs command to run to batch lint on the el files in a project.
It requires three arguments, the init-directory, a file to load and a
list of expanded file names. The `rrepo-elp-test-directory' is created for a
place where this command can be targeted.")

(defvar rrepo-elp-package-requirements-regex "^;;[ ]*Package-Requires:.*$"
  "The regex used to find package requirements in Emacs Lisp files.")

(require 'rrepo)
(require 'package-build)
(require 'package-vc)
(require 'elisp-lint)
(require 'elpa-deploy)
(require 'ox-texinfo)

;; These are lookup functions for the keybinds. When called they
;; look at the repo, and find the functions with these keywords
;; which can apply to that repo, it's category or library.
;; They create a function with name, that can bee looked up
;; with keyword. We connect the keyword lookup with the actual
;; function to be used at the bottom.
;;
;; Once a function and keyword can be looked up through on of these,
;; anyone can associate a function with that keyword for a repo,
;; category or library.
;;
;; Functions for rrepo-installed-mode, or calling from code with
;; an install-id.

;; Rrepo has :lint, :compile, batch-compile and deploy commands already.

(rrepo-make-cmd-this-func 'rrepo-elp-readme->texi-this :readme-texi)
(rrepo-make-cmd-this-func 'rrepo-elp-recipe-this :recipe)
(rrepo-make-cmd-this-func 'rrepo-elp-batch-lint-this :batch-lint)
(rrepo-make-cmd-this-func 'rrepo-elp-package-lint-this :package-lint)

(rrepo-make-config-cmd-this-func 'rrepo-elp-vc-install-this :vc-install)
(rrepo-make-config-cmd-this-func 'rrepo-elp-vc-upgrade-this :vc-upgrade)
(rrepo-make-config-cmd-this-func 'rrepo-elp-pkg-delete-this :pkg-delete)

(rrepo-make-config-cmd-func 'rrepo-elp-vc-install :vc-install)
(rrepo-make-config-cmd-func 'rrepo-elp-vc-upgrade :vc-upgrade)
(rrepo-make-config-cmd-func 'rrepo-elp-pkg-delete :pkg-delete)

;; Functions for outside of Rrepo with prompting.
;; I keep wanting to do this when I'm not in rrepo.
;; I'm in magit and realize I forgot...
(rrepo-make-cmd-this-?-func 'rrepo-elp-readme->texi-this-? :readme-texi)

"Add the Elisp package keybinds into the Rrepo maps."
;; Add to the Rrepo installed mode map.
(bind-keys :map rrepo-installed-mode-map
  ("p c" . rrepo-batch-compile-this)
  ("p d" . rrepo-deploy-this)
  ("p D" . rrepo-elp-pkg-delete-this)
  ("p i" . rrepo-elp-vc-install-this)
  ("p l" . rrepo-lint-this)
  ("p L" . rrepo-elp-batch-lint-this)
  ("p p" . rrepo-elp-package-lint-this)
  ("p r" . rrepo-elp-recipe-this)
  ("p t" . rrepo-elp-readme->texi-this)
  ("p u" . rrepo-elp-vc-upgrade-this))

(bind-keys :map rrepo-mode-map
  ("P d" . rrepo-elp-pkg-delete)
  ("P i" . rrepo-elp-vc-install)
  ("P u" . rrepo-elp-vc-upgrade))

(bind-keys :map rrepo-map
  ("P d" . rrepo-elp-readme->texi-this-?))

;;----------------------------------------------------------------------
;; Package actions for ELP type repos.
;;----------------------------------------------------------------------

;; Use lib-require to fill in the requirements.  ???? Maybe ?

;; ---------------------------- A replacement for Package-build Recipe mode.

;; Beyond Github, Gitlab, Codeberg and Sourcehut, only git and hg are
;; supported. We have all of those answers. Git and Hg require a full
;; repository URL, the others require a user-name/repo-name. PIA.
;; package build should take the url and figure it out. Tempted to put
;; git or hg and the url for everything. Something to test. what a waste
;; of code.

;; Test this. If it works, do it and forget that fetcher BS.

;; All a bit of extra work for nothing. They should do the
;; extra work and let us give the full URL n'importe quoi.
;; bad programming of package-build.
;;
;; Doing it here, for us.

;;;###autoload
(defvar rrepo-elp-package-recipe-mode-map
  (let ((map (make-sparse-keymap)))
    (define-key map (kbd "C-c C-c") 'rrepo-elp-package-build-current-recipe)
    (define-key map (kbd "C-c C-n") 'rrepo-elp-package-build-create-recipe)

    map)
  "Keymap for `rrepo-elp-package-recipe-mode'.")

;;;###autoload
(if (fboundp 'lisp-data-mode) ; Since Emacs 28.1.
    (define-derived-mode rrepo-elp-package-recipe-mode lisp-data-mode "Melpa-Recipe"
      "Major mode for buffers holding Melpa package recipes."
      :group 'rrepo
      (rrepo-elp-package-recipe-mode--enable))
  (define-derived-mode rrepo-elp-package-recipe-mode emacs-lisp-mode "Melpa-Recipe"
    "Major mode for buffers holding Melpa package recipes."
    :group 'rrepo
    (rrepo-elp-package-recipe-mode--enable)))

(defun rrepo-elp-package-recipe-mode--enable ()
  "I didn't write this, what it does should be obvious I guess.

Its for setting up the recipe mode.

The author certainly thought it was obvious. Sets a bunch of
local variables for package-build. Adds a hook for whitespace
cleanup and writes a message about building or creating a
recipe. I suppose it's clear enough.

Sets the package build working and archive directories, and
the build recipies dir, which is clearly not correct to just
be set to to the `default-directory', unless the `default-directory'
was set correctly beforehand.

Fixed from original package-build code:
The build-recipes-dir is now
explicitly set to emacs-user-directory/elpa/recipes/.

See, doc strings are good things. Why was this code allowed?"

  (setq-local package-build-recipes-dir rrepo-elp-recipe-path)
  (setq-local package-build-working-dir (expand-file-name "../working/"))
  (setq-local package-build-archive-dir (expand-file-name "../packages/"))
  (setq-local flycheck-checkers nil)
  (setq-local indent-tabs-mode nil)
  (setq-local require-final-newline t)
  (add-hook 'before-save-hook #'whitespace-cleanup nil t)
  (message "%s" (substitute-command-keys "\
Use \\[rrepo-elp-package-build-current-recipe] to build this recipe, \
\\[rrepo-elp-package-build-create-recipe] to create a new recipe")))

(defun rrepo-elp-diviner-fetcher (url clone-backend)
  "Figure out the package forge fetcher.
Use the URL,and the CLONE-BACKEND. A lot of work to makeup for a bad
interface. Really only supports Git or Hg/Mercurial. The `forges' are
Github, Gitlab, Codeberg and Sourcehut. For them, supply the name, if
not, use clone-backend to determine if it is Git or Hg, nothing else is
supported."

  ;; Look for forge fetchers first. PIA.
  ;; github, gitlab, codeberg, sourcehut.
  (let ((fetcher
         (car (seq-filter (lambda (fetcher)
                            (string-match (format "%s" fetcher) (downcase url)))
                          package-recipe--forge-fetchers))))
    (if fetcher
        fetcher
      ;; Git ou HG est toute qui rest.
      (cond
       ((not clone-backend) 'git)
       ((eq clone-backend 'Git) 'git)
       ((eq clone-backend 'Hg) 'hg)
       (t  "Invalid Repo type, only git or hg supported.")))))

(defun rrepo-elp-format-user-repo (url)
  "From URL format a string with user/repo.
This exists solely for the `forge' fetchers. supply
only the end of the URL."
  (let* ((parts (reverse (file-name-split
                          (cadr (string-split url ":")))))
         (repo (car parts))
         (user (cadr parts)))
    (format "%s/%s" user repo)))

(defun rrepo-elp-format-recipe (name  url clone-backend)
  "Format a package-build recipe.
Uses the NAME and URL and CLONE-BACKEND to format a recipe."
  (let ((fetcher (rrepo-diviner-fetcher url clone-backend)))
    (concat
     (format "(%s\n" name)
     (format " :fetcher %s\n" fetcher)
     (if (memq fetcher package-recipe--forge-fetchers)
         (format " :repo \"%s\")\n" (rrepo-elp-format-user-repo url))
       (format " :url \"%s\")\n" url)))))

;;;###autoload
(defun rrepo-elp-create-recipe-cmd (path _)
  "Make a package recipe for a repo.
Use PATH and DEBUG as needed.
Does the same thing as `package-build-create-recipe' but
has no need to prompt for information. Creates a fully
formed package recipe. Also saves the recipe in the current
repository so that it may be used later for a pull request.

The recipe buffer will be in rrepo-elp-recipe-mode which is a very
simple mode based on the package-build-recipe-mode. You can
create a new recipe or build and maybe install the current one.

Does no fail if the recipe already exists. It simply loads
it rather than over-writing it.

Asks to build the package at the end. If yes a build is started.

Otherwise it be built later. Invoking build writes the recipe
to the the recipes directory without extension and switches to that
file for the build process."
  (interactive)
  (let* ((install (rrepo-get-install-from-path path))
         (config (rrepo-install->config (car install)))
         (url (alist-get :url config))
         (clone-backend (alist-get :clone-backend config))
         (type (alist-get :type config))
         (name (file-name-base url))
         (recipe-file (expand-file-name
                       name
                       package-build-recipes-dir))

         (repo-recipe-file (file-name-concat
                            path
                            (concat name ".recipe")))

         (recipe (rrepo-elp-format-recipe name url clone-backend)))

    ;; don't fail, just reopen.
    (with-current-buffer (find-file rrepo-recipe-file)
      (if (file-exists-p recipe-file)
          (message "Recipe already exists. Reopening")
        (save-excursion
          (insert recipe))))

    ;; not sure I need to explicitly state this. TEST IT.
    (rrepo-elp-package-recipe-mode)

    (if (y-or-n-p "Build this package ? ")
        (rrepo-elp-package-build-current-recipe)

      (message "C-c C-c to build this package.")))
  nil)

;;;###autoload
(defun rrepo-elp-package-build-current-recipe ()
  "Build archive for the recipe defined in the current buffer.

This exists to improve the process of creating a recipe and
building and installing a package. It keeps your recipe local
to your package only copying it to the `package-build-recipes-dir'
when building. Once there it can be rebuilt as desired.

Come back here with `rrepo-elp-package-recipe-mode' if changes are needed to
keep everything in sync and up to date. Recalling this function does
no harm,and will bring you to where you want to be.

Package build is particular. We write our recipe file without extension
to the `package-build-recipes-dir' which is usually
`emacs-user-directory'/elpa/recipes. The recipe name becomes the package
name. We then switch to that file in the buffer and let package-build
have it's way.

The original recipe file stays as package-name.recipe in the package.
You can invoke rrepo-elp-create-recipe again to visit it, and rebuild in the
case you need to make changes.

There are of course, the usual package-build functions which act upon
the recipes already saved in the recipes directory."

  (interactive)
  (let* ((recipe-name (file-name-base
                       (file-name-sans-extension
                        (buffer-file-name))))
         (recipe-path (expand-file-name recipe-name
                                        package-build-recipes-dir)))

    (when (buffer-modified-p)
      (message "Saving buffer before copy to recipes directory.")
      (save-buffer))

    (message "Writing Recipe to %s for package-build" recipe-path)
    (write-region (point-min) (point-max) recipe-path))

  (with-current-buffer (find-file recipe-path)
    (check-parens)
    (let ((name (file-name-nondirectory (buffer-file-name))))
      (package-build-archive name t)
      (let ((entry (assq (intern name) (package-build-archive-alist)))
            (output-buffer-name "*package-build-archive-entry*"))
        (with-output-to-temp-buffer output-buffer-name
          (princ ";; Please check the following package descriptor.\n")
          (princ ";; If the correct package description or dependencies are missing,\n")
          (princ ";; then the source .el file is likely malformed, and should be fixed.\n")
          (pp entry))
        (with-current-buffer output-buffer-name
          (if (fboundp 'lisp-data-mode) (lisp-data-mode) (emacs-lisp-mode))
          (view-mode))
        (when (y-or-n-p "Install new package? ")
          (package-install-file (package-build--artifact-file entry)))))))

;;----------------------------------------------------------Readme->Texi

(defun rrepo-elp-real-file-name-base (path)
  "Return the filename base of PATH even if it ends with /."
  (file-name-base
   (if (equal "/"
              (substring path (1-(length path)) (length path) ))
       (substring path 0 (1- (length path)))
     path)))

;;;###autoload
(defun rrepo-elp-readme->texi-here ()
  "Convert Readme.org to texi in the current buffer's directory.
It is only necessary to be in the working default directory where the
README.org file can be found. The result will be a .texi file named
after the base-name in the url from the repository's configuration."
  (interactive)
  (rrepo-readme->texi-cmd
   (rrepo-elp-real-file-name-base default-directory)))

(defun rrepo-elp-readme->texi-cmd (path _)
  "Create a texi file named after the package from the README.org file.
Uses PATH to locate the repository. The DEBUG toggle value can be used
as desired. The README.org file for the project will be converted to a
texi file named after the base-name from the repository's URL.
DEBUG is unused."
  (interactive)
  (let* ((readme (file-name-concat path "README.org"))
         (readme-texi (file-name-concat path "README.texi"))
         (readme-buffer (find-buffer-visiting readme))
         (current-buffer (current-buffer))
         (texi-name (file-name-concat
                     path
                     (concat (file-name-base path) ".texi"))))

    (when (and readme-buffer
               (buffer-modified-p readme-buffer))
      (if (yes-or-no-p "README.org is not saved. Save it ? ")
          (save-buffer)))

    (if (f-file? readme)
        (with-current-buffer (find-file readme)
          (org-texinfo-export-to-texinfo)
          (rename-file readme-texi texi-name t)
          (message "Rrepo: Created file: %s" texi-name)
          (if (not readme-buffer)
              (kill-buffer)
            (when (not (equal readme-buffer current-buffer))
              (previous-buffer))))
      (message "Rrepo: Expecting to find a readme file. %s." readme)))
  nil)

;;-------------------------------------------- Compile in Pure Emacs install

(defun rrepo-elp-get-package-requirements (el-file)
  "Gather the package requirements into a list from an EL-FILE."
  (with-current-buffer (get-buffer-create rrepo-work-buffer)
    (erase-buffer)
    (insert-file-contents el-file)

    (let ((package-line
           (thread-last (split-string
                         (buffer-substring-no-properties
                          (point-min) (point-max))
                         "\n")

                        (seq-filter
                         (lambda (line)
                           (string-match rrepo-elp-package-requirements-regex
                                         line)))
                        car)))

      (kill-buffer rrepo-work-buffer)
      (if package-line
          (read (cadr (string-split package-line ":")))
        '()))))

(defun rrepo-elp-get-el-files-in-repo (repo-path)
  "Return a list of expanded Emacs Lisp file names in repository.
The repository should be located at the path indicated by REPO-PATH."
  (mapcar #'expand-file-name
          (directory-files-recursively repo-path "\.el$")))

(defun rrepo-elp-get-package-requirements-for-repo (repo-path)
  "Get the packages required by the Emacs Lisp files in repository.
Searches REPO-PATH for all .el files in the repostiory for required
packages and returns unique list."
  (seq-filter
   (lambda (pkg)  (not (equal (car pkg) 'emacs)))
   (delete-dups
    (remove nil
            (apply #'append
                   (mapcar #'rrepo-elp-get-package-requirements
                           (rrepo-elp-get-el-files-in-repo repo-path)))))))

(defun rrepo-elp-list-package-names (package-list)
  "Turn the PACKAGE-LIST into a string of names."
  (mapcar (lambda (pkg) (car pkg))
          package-list))

(defun rrepo-elp-make-pkg-init (package-list)
  "Create package load code to go into an init.el file.
Intended to be used for byte compiling an Emacs Lisp package
in a clean environment. PACKAGE-LIST should be a list of cons
like the package list found in the Requirements: section of
a package header."
  (concat
   ";; -*- lexical-binding: t -*-
   (require 'package)
   (setq package-archives
         '((\"gnu-elpa\" . \"https://elpa.gnu.org/packages/\")
           (\"gnu-elpa-devel\" . \"https://elpa.gnu.org/devel/\")
           (\"nongnu\" . \"https://elpa.nongnu.org/nongnu/\")
           (\"melpa\" . \"https://melpa.org/packages/\")))\n\n"

   "(package-initialize)\n"
   "(setq package-selected-packages '"
   (format "%s" (append '(elisp-lint package-lint)
                        (rrepo-elp-list-package-names package-list)))
   ")\n"
   "(package-install-selected-packages t)\n\n"
   "(require 'elisp-lint)\n"
   "(require 'package-lint)\n\n"
   "(setopt indent-tabs-mode nil)\n"
   "(setopt sentence-end-double-space nil)\n"
   "(setopt fill-column 80)\n"))

(defun rrepo-elp-make-dir-local-for-elisp-lint ()
  "Make a dir-local file for emacs-lint.
There doesn't seem to be an easy way to make emacs-lint behave
nicely so this will have to do. Setting these values in init.el
had absolutely no effect.

Set the fill column to something
reasonable and tell it to shutup about tabs.

This doesn't actually work at all."
  "((emacs-lisp-mode . ((fill-column . 80)
                       (indent-tabs-mode . nil)
                       (elisp-lint-ignored-validators . (\"byte-compile\"))
                       (elisp-lint-indent-specs . ((describe . 1)
                                                   (it . 1))))))")

(defun rrepo-elp-batch-compile-path ()
  "Runtime concatenation of `rrepo-home' and the `rrepo-elp-test-directory'."
  (expand-file-name rrepo-elp-test-directory rrepo-home))

(defun rrepo-elp-make-test-init-el (package-list)
  "Create an init.el file which will load the given packages.
Intended to be used for byte compiling an Emacs Lisp package
in a clean environment. PACKAGE-LIST should be a list of cons
like the package list found in the Requirements: section of
a package header.

The files created are init.el to install the needed packages
and .dir-locals.el to make emacs-lint be reasonable."

  (let ((full-path (rrepo-elp-batch-compile-path)))
    (when  (f-directory? full-path)
      (delete-directory full-path t))

    (make-directory full-path t)

    (when package-list
      (with-temp-file
          (file-name-concat full-path "init.el")
        (insert
         (rrepo-elp-make-pkg-init package-list))))

    (with-temp-file
        (file-name-concat full-path ".dir-locals.el")
      (insert
       (rrepo-elp-make-dir-local-for-elisp-lint)))))

;;;###autoload
(defun rrepo-elp-batch-package-lint-cmd (path _)
  "Run a batch package lint on the repository at PATH.

DEBUG, the second argument, is unused.

This should be a repository with Emacs Lisp code. An init file
to load required packages is created based on any
`Package Requires:' lines in the headers of the .el files.

Creates a temporary test directory with an init.el to load
the packages required by the repository. It then invokes a batch
Emacs command with that directory as the `--init-directory'.
The package-lint command is formatted according
to the value of `rrepo-elp-batch-package-lint-command-format' the call
is given the list of Emacs Lisp files in the repository.

Returns a shell command string after everything is set up. Rrepo will
run the shell command as part of the cmd process."

  (rrepo-elp-batch-cmd path
              rrepo-elp-package-lint-args
              rrepo-elp-batch-package-lint-command-format))

;;;###autoload
(defun rrepo-elp-batch-lint-cmd (path _)
  "Run a batch compile on the repository at PATH.

DEBUG, the second argument, is unused.

This should be a repository with Emacs Lisp code. An init file
to load required packages is created based on any
`Package Requires:' lines in the headers of the .el files.

Creates a temporary test directory with an init.el to load
the packages required by the repository. It then invokes a batch
Emacs command with that directory as the `--init-directory'.
The emacs-lint command is formatted according
to the value of `rrepo-elp-batch-elisp-lint-command-format' call
is given the list of Emacs Lisp files in the repository.

Returns a shell command string after everything is set up. Rrepo will
run the shell command as part of the cmd process."

  (rrepo-elp-batch-cmd path
              rrepo-elp-batch-lint-args
              rrepo-elp-batch-elisp-lint-command-format))

;;;###autoload
(defun rrepo-elp-batch-compile-pure-cmd (path _)
  "Run a batch compile on the repository at PATH.

DEBUG is unused.

This should be a repository with Emacs Lisp code. An init file
to load required packages is created based on any
`Package Requires:' lines in the headers of the .el files.

Creates a temporary test directory with an init.el to load
the packages required by the repository. It then invokes a batch
Emacs command with that directory as the `--init-directory'.
The emacs-lint command is formatted according
to the value of `rrepo-elp-batch-compile-command-format' the call
is given the list of Emacs Lisp files in the repository.

Returns a shell command string after everything is set up. Rrepo will
run the shell command as part of the cmd process."
  (rrepo-elp-batch-cmd path
              rrepo-elp-batch-compile-args
              rrepo-elp-batch-compile-command-format))

(defun rrepo-elp-batch-cmd (path batch-args format-string)
  "Create a batch command with BATCH-ARGS and FORMAT.

DEBUG, the second argument, is unused.

This should be a repository with Emacs Lisp code. An init file
to load required packages is created based on any
`Package Requires:' lines in the headers of the .el files.

Creates a temporary test directory with an init.el to load
the packages required by the repository. It then invokes a batch
Emacs command with that directory as the `--init-directory'.
The `batch-byte-compile' function is given the list of Emacs
Lisp files in the repository.

Returns a shell command string after everything is set up. Rrepo will
run the shell command as part of the cmd process."
  (interactive)

  (let* ((init-file-path
          (file-name-concat
           (rrepo-elp-batch-compile-path) "init.el")))

    (rrepo-elp-make-test-init-el
     (rrepo-elp-get-package-requirements-for-repo path))

    ;; Tell Rrepo we want it to use compile for the process.
    (format ":compile %s"
            (format format-string
                    ;;rrepo-elp-batch-elisp-lint-command-format
                    (rrepo-elp-batch-compile-path)
                    init-file-path
                    batch-args
                    (mapconcat #'identity
                               (rrepo-elp-get-el-files-in-repo path) " ")))))

;;-------------------------------------------------------Deploy

;; This is so easy it feels ridiculous.

(defun rrepo-elp-deploy-cmd (path _)
  "Deploy repository at PATH as a package.
Put it in the archive at `rrepo-local-elpa-path'."
  (run-hooks rrepo-elp-pre-deploy-hook)
  (elpa-deploy path rrepo-elp-path)
  nil)

;;------------------------------------------------------package-vc
;; Install and upgrade packages directly from their repo.
;; package-delete works like all packages, from the name.

(defun rrepo-elp-vc-install-cmd (config)
  "Run `package-vc-install' using the information from CONFIG."
  (let-alist config
    (package-vc-install .:url :last-release .:backend .:name)))

(defun rrepo-elp-vc-upgrade-cmd (config)
  "Run `package-vc-upgrade' using the information from CONFIG."
  (let-alist config
    (package-vc-upgrade (package-get-descriptor .:name)))

(defun rrepo-elp-pkg-delete-cmd (config)
  "Delete installed package with CONFIG using `package-delete'."
  (let-alist config
    (package-delete .:name))

;;----------------------------------------------------Assign functions.

;; The made commands we put in our keybinds will use their command key
;; to look up those assigned here to find the function to call. They
;; will pass the path or the configuration depending upon the type of
;; function they are.

;; Assign commands to the Elisp category commands list.
  (rrepo-update-cat-commands 'Elisp '(:readme-texi . rrepo-elp-readme->texi-cmd)
                             "rrepo-elp.el"))
;;----------------------------------------------------Assign functions.

;; The made commands we put in our keybinds will use their command key
;; to look up those assigned here to find the function to call. They
;; will pass the path or the configuration depending upon the type of
;; function they are.

;; Assign commands to the Elisp category commands list.
;; pass the filename so that rrepo can declare and find the function.
  (rrepo-update-cat-commands 'Elisp '(:readme-texi . rrepo-elp-readme->texi-cmd)
                             "rrepo-elp.el"))

;; Assign commands to the Elisp category commands list.
(rrepo-update-cat-commands 'Elisp '(:readme-texi . rrepo-elp-readme->texi-cmd)
                           "rrepo-elp.el")
(rrepo-update-cat-commands 'Elisp '(:batch-lint . rrepo-elp-batch-lint-cmd)
                           "rrepo-elp.el")
(rrepo-update-cat-commands 'Elisp
                           '(:batch-compile . rrepo-elp-batch-pure-compile-cmd)
                           "rrepo-elp.el")
(rrepo-update-cat-commands 'Elisp '(:deploy . rrepo-elp-deploy-cmd))
(rrepo-update-cat-commands 'Elisp
                           '(:recipe . rrepo-elp-create-recipe-cmd)
                           "rrepo-elp.el")

;; rrepo-mode commands
(rrepo-update-cat-commands 'Elisp '(:vc-install . rrepo-elp-vc-install-cmd)
                            "rrepo-elp.el")
(rrepo-update-cat-commands 'Elisp '(:vc-upgrade . rrepo-elp-vc-upgrade-cmd)
                           "rrepo-elp.el")
(rrepo-update-cat-commands 'Elisp '(:pkg-delete . rrepo-elp-pkg-delete-cmd)
                           "rrepo-elp.el")
(provide 'rrepo-elp)
;;; rrepo-elp.el ends here.
