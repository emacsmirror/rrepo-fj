;;; rrepo-fj.el --- Rrepo functions to access Forejo.  -*- lexical-binding: t  -*-

;; Author: Erica Lina Qi (Zenie) <EricaLinaQi@posteo.com>
;; Copyright (C) 2025 Erica Lina Qi <EricaLinaQi@posteo.com>
;;
;; Package-Requires: ((emacs "29.1")(f "0.0")(fj "0.0"))
;; Keywords: git tools vc
;; URL: https://codeberg.org/ZeniesQis/rrepo-fj.git
;; Version: 0.14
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

;; The `rrepo-fj-batch-compile' function searches all the el files in the repository
;; to accumulate a Packages-required list. It then uses that list to create
;; and invoke an Emacs instance with just those packages installed where it
;; can then compile your entire package. This is an extreme way of checking
;; that you have not missed a required package or that your programming
;; environment is not fulfilling some need in your package.

;; This function was a small pain point for my workflow. The
;; function `rrepo-fj-readme->pkg-texi-cmd' is to convert the README.org of a
;; project into a .texi file and rename it to the basename of the
;; repository's URL. It's not a lot, but remembering and doing it
;; manually after every doc update is tedious. This is an easy way
;; to provide an Emacs info manual for your package which seems to
;; be increasing in popularity.
;;
;; If you want to apply to Melpa the function you will need is
;; `rrepo-fj-create-recipe-cmd'. This function is modeled after
;; `package-build-create-recipe' which is not particularly flexible or
;; friendly in it's use or the parameters it has.
;; `rrepo-fj-create-recipe-cmd' will use all the information it has to
;; create a fully formed recipe which in addition to doing the usual
;; recipe-mode buffer will write a .recipe file to the repository named
;; after the basename of the repository. This file can be easily copied
;; to your Melpa fork for your pull-request.

;; If you would like to deploy your package in your own ELPA, then all you
;; need is the `rrepo-fj-deploy' function. This is provided by the elpa-deploy
;; package. There is a variable, `rrepo-fj-path' which should
;; be set to where your archive is. Rrepo takes care of the rest.

;;; Code:

(defvar rrepo-fj-path "~/play/local-elpa"
  "The path to your local Emacs Lisp Package Archive.")

(defvar rrepo-fj-pre-deploy-hook nil
  "Hooks to run before executing a deployment.")

(defvar rrepo-fj-recipe-path (expand-file-name "elpa/recipes"
                                                user-emacs-directory)
  "The path to where elpa recipes will be built and installed from.
elpa/recipes is the usual place, so that packages are installed
into your elpa directory. Expanded from `emacs-user-directory'")

(defvar rrepo-fj-test-directory "emacs-batch-compile"
  "The test directory for running clean byte compiles on repositories.
This directory will be placed under the `rrepo-home' directory.

It will be created and destroyed as needed in order to create a clean
Emacs environment with only the packages required by the Emacs Lisp
repository. This will only exis/dept to run a `batch-byte-compile' on the
Emacs Lisp files in the repository.")

(defvar rrepo-fj-batch-lint-args "--no-indent"
  "This is the value applied to the 3rd position of the
batch-elisp-lint-command-format below.")

(defvar rrepo-fj-batch-package-lint-args ""
  "This is the value applied to the 3rd position of the
batch-elisp-lint-command-format below.")

(defvar rrepo-fj-batch-compile-args ""
  "This is the value applied to the 3rd position of the
format-strings below.")

(defvar rrepo-fj-batch-compile-command-format
  "emacs --init-directory=%s -q --no-site-file -batch\
 -l %s -f batch-byte-compile %s %s"
  "An Emacs command to run to batch compile on the el files in a project.
It requires three arguments, the init-directory, a file to load and a
list of expanded file names. The `rrepo-fj-test-directory' is created for a
place where this command can be targeted.")

(defvar rrepo-fj-batch-elisp-lint-command-format
  "emacs --init-directory=%s -q --no-site-file -batch\
 -l %s -f elisp-lint-files-batch %s %s"
  "A n Emacs command to run elisp-lint-files in batch on the el files in a project.
It requires four arguments, the init-directory, a file to load, arguments, and a
list of expanded file names. Arguments should be a string of arguments for
the elisp-lint-files-batch function, such as \"--no-indent\".
The variable `rrepo-fj-lint-files-batch-args' is used in this position.
The `rrepo-fj-test-directory' is created for a
place where this command can be targeted.")

(defvar rrepo-fj-batch-package-lint-command-format
  "emacs --init-directory=%s -q --no-site-file -batch\
 -l %s -f package-batch-lint-and-exit %s %s"
  "An Emacs command to run to batch lint on the el files in a project.
It requires three arguments, the init-directory, a file to load and a
list of expanded file names. The `rrepo-fj-test-directory' is created for a
place where this command can be targeted.")

(defvar rrepo-fj-package-requirements-regex "^;;[ ]*Package-Requires:.*$"
  "The regex used to find package requirements in Emacs Lisp files.")

(require 'rrepo)
(require 'fj)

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


fj-repo-list-issues.
fj-repo-list-pulls
fj-create-issue
fj-repo-readme
repo-create

;; just go to fj. No need for a cmd.
fj-list-repos

;; for rrepo-installed-mode
(rrepo-make-config-cmd-this-func 'rrepo-fj-create-this :create)
(rrepo-make-config-cmd-this-func 'rrepo-fj-list-issues-this :list-issues)
(rrepo-make-config-cmd-this-func 'rrepo-fj-list-create-issue-this :create-issue)
(rrepo-make-config-cmd-this-func 'rrepo-fj-list-pulls-this :list-pulls)
(rrepo-make-config-cmd-this-func 'rrepo-fj-readme-this :readme)

;; for rrepo-mode
(rrepo-make-config-cmd-func 'rrepo-fj-create :create)
(rrepo-make-config-cmd-func 'rrepo-fj-list-issues-this :list-issues)
(rrepo-make-config-cmd-func 'rrepo-fj-list-create-issue-this :create-issue)
(rrepo-make-config-cmd-func 'rrepo-fj-list-pulls-this :list-pulls)
(rrepo-make-config-cmd-func 'rrepo-fj-readme-this :readme)

;; Functions for outside of Rrepo with prompting.
;; I keep wanting to do this when I'm not in rrepo.
;; I'm in magit and realize I forgot...
(rrepo-make-cmd-this-?-func 'rrepo-fj-readme->texi-this-? :readme-texi)

"Add the Elisp package keybinds into the Rrepo maps."
;; Add to the Rrepo installed mode map.
(bind-keys :map rrepo-installed-mode-map
  ("F F" . fj-list-repos)
  ("F c" . rrepo-fj-create-this)
  ("F i" . rrepo-fj-list-issues-this)
  ("F I" . rrepo-fj-create-issue-this)
  ("F p" . rrepo-fj-list-pulls-this)
  ("F r" . rrepo-fj-readme-this))

(bind-keys :map rrepo-mode-map
  ("F F" . fj-list-repos)
  ("F c" . rrepo-fj-create)
  ("F i" . rrepo-fj-list-issues)
  ("F I" . rrepo-fj-create-issue)
  ("F p" . rrepo-fj-list-pulls)
  ("F r" . rrepo-fj-readme))

;;----------------------------------------------------------Readme->Texi

(defun rrepo-fj-get-repo-of-config (config)
  (let ((name (alist-get :name config) ))
    (seq-filter (lambda (repo)
                  (string-match name
                                (alist-get 'name repo)))
                (fj-get-repos))))

(defun rrepo-fj-get-owner-of-repo (repo)
  "Get the owner of the REPO"
  (alist-get 'owner repo))

(defun rrepo-create (&optional name description)
  "Create a new repo using NAME and DESCRIPTION.
Save its URL to the kill ring."
  (interactive)
  (let* ((name (or name (read-string "Repo name: ")))
         (desc (or description (read-string "Repo description: ")))
         (params `(("name" . ,name)
                   ("description" . ,desc)))
         (resp (fj-post "user/repos" params :json)))
    (fedi-http--triage resp
                       (lambda (resp)
                         (let* ((json (fj-resp-json resp))
                                (url (alist-get 'html_url json)))
                           (message "Repo %s created! %s" name url)
                           (kill-new url))))))

(defun rrepo-create-cmd (config)
  "A Rrepo command to create a new remote repo for CONFIG."
  (let-alist config
    (rrepo-create .:name .:description)))

(defun rrepo-list-issues-cmd (config)
  "A Rrepo command to list-issues for repo in CONFIG."
  (fj-list-issues (rrepo-fj-get-repo-of-config config)))

(defun rrepo-fj-create-issue-cmd (config)
  "A Rrepo command to create an issue for repo in CONFIG."
  (let* ((rrepo (rrepo-fj-get-repo-of-config config))
         (owner (alist-get 'owner repo)))
    (fj-list-pulls repo owner))
  (fj-issue-compose)
  (setq fj-compose-repo repo
        fj-compose-repo-owner owner)
  (fedi-post--update-status-fields))

(defun rrepo-list-pulls-cmd (config)
  "A Rrepo command to list pull requests for repo in CONFIG."
 (let* ((rrepo (rrepo-fj-get-repo-of-config config))
         (owner (alist-get 'owner repo)))
   (fj-list-pulls repo owner)))

(defun rrepo-readme-cmd (config)
  "A Rrepo command to load the remote readme for repo in CONFIG."
  (let* ((rrepo (rrepo-fj-get-repo-of-config config))
         (owner (alist-get 'owner repo)))
    (fj--repo-readme repo owner)))


;;----------------------------------------------------Assign functions.

;; The made commands we put in our keybinds will use their command key
;; to look up those assigned here to find the function to call. They
;; will pass the path or the configuration depending upon the type of
;; function they are.

;;----------------------------------------------------Assign functions.

;; The made commands we put in our keybinds will use their command key
;; to look up those assigned here to find the function to call. They
;; will pass the path or the configuration depending upon the type of
;; function they are.

;; Assign commands to the Elisp category commands list.
;; pass the filename so that rrepo can declare and find the function.
;; Assign commands to the Rrepo system commands list.
(rrepo-update-commands '(:create . rrepo-fj-create-cmd)
                           "rrepo-fj.el")
(rrepo-update-commands '(:batch-lint . rrepo-fj-list-issues-cmd)
                           "rrepo-fj.el")
(rrepo-update-commands '(:batch-compile . rrepo-fj-create-issue-cmd)
                           "rrepo-fj.el")
(rrepo-update-commands '(:deploy . rrepo-fj-list-pulls-cmd))
(rrepo-update-commands '(:recipe . rrepo-fj-readme-cmd)
                           "rrepo-fj.el")
(provide 'rrepo-fj)
;;; rrepo-fj.el ends here.
