;;; rrepo-elpa.el --- Rrepo functions to make elpas.  -*- lexical-binding: t  -*-

;; Author: Erica Lina Qi (Zenie) <EricaLinaQi@posteo.com>
;; Copyright (C) 2025 Erica Lina Qi <EricaLinaQi@posteo.com>
;;
;; Package-Requires: ((emacs "29.1") (f "0.0") (deploy-elpa "0.0")(package-build "4.0.0"))
;; Keywords: git tools vc
;; URL: https://codeberg.org/ZeniesQis/rrepo-elpa.git
;; Version: 0.1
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
;; Package Archive. Checkdoc and byte-compile your entire project
;; in a pure Emacs environment. Make a .texi doc file, a Melpa recipe, or deploy
;; directly to a local elpa that you keep publicly or privately.
;;
;; Introduction:
;;
;; There are three functions specifically related to `elp' type repositories.
;; These are common actions if you are creating Emacs packages for Melpa/Elpa.
;; Two of the functions are not limited to `elp' repositories, but are most
;; likely to be used there.  All three functions are available under 'P' in
;; the rrepo-installed-mode. The best part is that it is no longer necessary
;; to remember how to do each of these things, or doing the little steps
;; necessary to do them.

;; The first is `rrepo-compile-check-this' This will recursively
;; `bytecompile' and `checkdoc' every .el file in the repository. This
;; is not special and it does it within the environment of your Emacs.
;; But it is very convenient for checking doc and compiler warnings. A
;; batch compile test will be more thorough.

;; The second function was a small pain point for my workflow. The
;; function `rrepo-readme->pkg-texi-this' is to convert the README.org of a
;; project into a .texi file and rename it to the basename of the
;; repository's URL. It's not a lot, but remembering and doing it
;; manually after every doc update is tedious.
;;
;; The third function is `rrepo-create-recipe-for-this'. This function is
;; modeled after `package-build-create-recipe' which is not particularly
;; flexible or friendly in it's use or the parameters it has.
;; `rrepo-create-recipe-for-this' will use all the information it has to
;; create a fully formed recipe which in addition to doing the usual
;; recipe-mode buffer will write file to the repository named after the
;; basename of the repository. This file can be easily copied to your
;; Melpa fork for your pull-request.

;;; Code:

(require 'rrepo)
(require 'package-build)
(require 'package-recipe-mode)
(require 'ox-texinfo)

(bind-keys rrepo-map
           :doc "A keymap of Rrepo actions."
           :name "Rrepo"
           "r" #'rrepo-readme->pkg-texi-here)

;;----------------------------------------------------------------------
;; Package actions for ELP type repos.
;;----------------------------------------------------------------------

;; Use lib-require to fill in the requirements.

;; FIXME We know if its mercurial. the clone backend will be hg.
;; That leaves no choices that must be guessed about the fetcher.


;; -----------------------------------------------------Recipe

(defun rrepo-elpa-diviner-fetcher (url)
  "Figure out the package forge fetcher from the URL.
Only looks at forge fetchers. If it is anything else
the url is used and someone will need to edit their recipe
to choose the fetcher."
  (let ((fetcher
         (car (seq-filter (lambda (fetcher)
                            (string-match (format "%s" fetcher) (downcase url)))
                          package-recipe--forge-fetchers))))
    (if fetcher
        fetcher
      (intern (completing-read
               "Fetcher: "
               package-recipe--fetchers
               nil t nil nil "github")))))

(defun rrepo-elpa-non-forge-fetchers ()
  "Return a list of the non-forge package fetchers."
  (seq-difference package-recipe--fetchers
                  package-recipe--forge-fetchers))

(defun rrepo-format-user-repo (url)
  "From URL format a string with user/repo."
  (let* ((parts (reverse (file-name-split
                          (cadr (string-split url ":")))))
         (repo (car parts))
         (user (cadr parts)))
    (format "%s/%s" user repo)))


(defun rrepo-elpa-format-recipe (name  url)
  "Format a package-build recipe.
Uses the NAME and URL to format a recipe."
  (let ((fetcher (rrepo-diviner-fetcher url)))
    (concat
     (format "(%s\n" name)
     (format " :fetcher %s\n" fetcher)
     (if (memq fetcher package-recipe--forge-fetchers)
         (format " :repo \"%s\")\n" (rrepo-elpa-format-user-repo url))
       (format " :url \"%s\")\n" url)))))

(defun rrepo-elpa-create-recipe-for-this (&optional install-id)
  "Make a package recipe for a repo.
Use INSTALL-ID if given. Otherwise use the current install.
Does the same thing as `package-build-create-recipe' but
has no need to prompt for information. Creates a fully
formed package recipe. Also saves the recipe in the current
repository so that it may be used later for a pull request.

Does no fail if the recipe already exists. It simply loads
it rather than loading then writing it.

Asks to build the package at the end. If yes a build is started."
  (interactive)
  (let* ((install-id (rrepo-get-id install-id))
         (install-path (rrepo-installation-path install-id))
         (config (rrepo-install->config))
         (url (alist-get :url config))
         (type (alist-get :type config))
         (name (file-name-base url))
         (recipe-file (expand-file-name
                       name
                       package-build-recipes-dir))

         (rrepo-recipe-file (file-name-concat install-path name))
         (recipe (rrepo-elpa-format-recipe name url)))

    (if (not (equal type 'elp))
        (message
         "Rrepo: Compile-check is only available for `elp' type repositories.")

      (progn
        (with-temp-file rrepo-recipe-file
          (insert recipe))

        ;; don't fail, just reopen.
        (with-current-buffer (find-file recipe-file)
          (if (file-exists-p recipe-file)
              (message "Recipe already exists. Reopening")
            (save-excursion
              (insert recipe))))

        (if (y-or-n-p "Build this package ? ")
            (package-build-current-recipe)

          (message "C-c C-c to build this package."))))))

;;----------------------------------------------------Compile-checkdoc

(defun rrepo-elpa-byte-compile-checkdoc (file)
  "Byte-compile and checkdoc a FILE."
  (byte-compile-file file)
  (checkdoc-file file))

(defun rrepo-elpa-compile-checkdoc-this (&optional install-id)
  "Byte compile and checkdoc all Emacs Lisp files in the repository.
Uses INSTALL-ID if given. Operates within the current Emacs session."
  (interactive)
  (let* ((install-id (rrepo-get-id install-id))
         (install-path (rrepo-installation-path install-id)))
    (message
     "Rrepo: Compiling and checking doc on .el files for repo: %s at path: %s."
     install-id install-path)
    (mapc #'rrepo-elpa-byte-compile-checkdoc (rrepo-get-el-files-in-repo install-path))) )

(defun rrepo-elpa-real-file-name-base (path)
  "Return the filename base of PATH even if it ends with /."
  (file-name-base
   (if (equal "/"
              (substring path (1-(length path)) (length path) ))
       (substring path 0 (1- (length path)))
     path)))

;;----------------------------------------------------------Readme->Texi

(defun rrepo-elpa-readme->pkg-texi-here ()
  "Convert Readme.org to texi in the current buffer's directory.
It is only necessary to be in the working default directory where the
README.org file can be found. The result will be a .texi file named
after the base-name in the url from the repository's configuration."
  (interactive)
  (rrepo-readme->pkg-texi-this
   (rrepo-elpa-real-file-name-base default-directory)))

(defun rrepo-elpa-readme->pkg-texi-this (&optional install-id)
  "Create a texi file named after the package from the README.org file.
Uses INSTALL-ID to locate the repository if given. The README.org file
for the project will be converted to a texi file named after the base-name
from the repository's URL."
  (interactive)
  (let* ((install-id (rrepo-get-id install-id))
         (install-path (rrepo-installation-path install-id))
         (readme (file-name-concat install-path "README.org"))
         (readme-texi (file-name-concat install-path "README.texi"))
         (readme-buffer (find-buffer-visiting readme))
         (current-buffer (current-buffer))
         (texi-name (file-name-concat
                     install-path
                     (concat (file-name-base install-path) ".texi"))))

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
      (message "Rrepo: Expecting to find a readme file. %s." readme))))


;;-------------------------------------------- Compile in Pure Emacs install

(defun rrepo-elpa-get-package-requirements (el-file)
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
                           (string-match rrepo-package-requirements-regex
                                         line)))
                        car)))

      (kill-buffer rrepo-work-buffer)
      (if package-line
          (read (cadr (string-split package-line ":")))
        '()))))

(defun rrepo-elpa-get-el-files-in-repo (repo-path)
  "Return a list of expanded Emacs Lisp file names in repository.
The repository should be located at the path indicated by REPO-PATH."
  (mapcar #'expand-file-name
          (directory-files-recursively repo-path "\.el$")))

(defun rrepo-get-package-requirements-for-repo (repo-path)
  "Get the packages required by the Emacs Lisp files in repository.
Searches REPO-PATH for all .el files in the repostiory for required packages
and returns unique list."
  (seq-filter (lambda (pkg)  (not (equal (car pkg) 'emacs)))
              (delete-dups (car (mapcar #'rrepo-elpa-get-package-requirements
                                        (rrepo-elpa-get-el-files-in-repo repo-path))))))

(defun rrepo-elpa-list-package-names (package-list)
  "Turn the PACKAGE-LIST into a string of names."
  (mapconcat (lambda (pkg)
               (format "%s" (car pkg)))
             package-list " "))

(defun rrepo-elpa-make-pkg-init (package-list)
  "Create package load code to go into an init.el file.
Intended to be used for byte compiling an Emacs Lisp package
in a clean environment. PACKAGE-LIST should be a list of cons
like the package list found in the Requirements: section of
a package header."
  (concat
   "(require 'package)
   (setq package-archives
         '((\"gnu-elpa\" . \"https://elpa.gnu.org/packages/\")
           (\"gnu-elpa-devel\" . \"https://elpa.gnu.org/devel/\")
           (\"nongnu\" . \"https://elpa.nongnu.org/nongnu/\")
           (\"melpa\" . \"https://melpa.org/packages/\")))\n\n"

   "(setq package-selected-packages '("
   (rrepo-elpa-list-package-names package-list)
   "))\n\n"
   "(package-install-selected-packages t)\n"))

(defun rrepo-elpa-batch-compile-path ()
  "Runtime concatenation of `rrepo-home' and the `rrepo-test-directory'."
  (expand-file-name rrepo-test-directory rrepo-home))

(defun rrepo-elpa-make-test-init-el (package-list)
  "Create an init.el file which will load the given packages.
Intended to be used for byte compiling an Emacs Lisp package
in a clean environment. PACKAGE-LIST should be a list of cons
like the package list found in the Requirements: section of
a package header."

  (let ((full-path (rrepo-elpa-batch-compile-path)))
    (when  (f-directory? full-path)
      (delete-directory full-path t))

    (make-directory full-path t)

    (when package-list
      (with-temp-file
          (file-name-concat full-path "init.el")
        (insert
         (rrepo-elpa-make-pkg-init package-list))))))

(defun rrepo-elpa-batch-compile-this (&optional install-id)
  "Run a batch compile on the repository with INSTALL-ID.

This should be a repository with Emacs Lisp code. An init file
to load required packages is created based on any
`Package Requires:' lines in the headers of the .el files.

Creates a temporary test directory with an init.el to load
the packages required by the repository. It then invokes a batch
Emacs command with that directory as the `--init-directory'.
The `batch-byte-compile' function is given the list of Emacs
Lisp files in the repository."
  (interactive)

  (let* ((install-id (rrepo-get-id install-id))
         (install-path (rrepo-installation-path install-id))
         (init-file-path
          (file-name-concat
           (rrepo-elpa-batch-compile-path) "init.el")))

    (rrepo-elpa-make-test-init-el
     (rrepo-elpa-get-package-requirements-for-repo install-path))

    ;; Run the batch command asynchronously with the temporary test
    ;; directory, to compile all Emacs Lisp files in the repository.
    (rrepo-command
     (format rrepo-batch-test-command-format
             (rrepo-elpa-batch-compile-path)
             init-file-path
             (mapconcat #'identity
                        (rrepo-elpa-get-el-files-in-repo install-path))
             " ")
     t t)))

(provide 'rrepo-elpa)
;;; rrepo-elpa.el ends here.
