;;; rrepo-fj.el --- Rrepo functions to integrate with Forejo  -*- lexical-binding: t  -*-

;; Author: Erica Lina Qi (Zenie) <EricaLinaQi@posteo.com>
;; Copyright (C) 2026 Erica Lina Qi <EricaLinaQi@posteo.com>
;;
;; Package-Requires: ((emacs "29.1")(f "0.0")(fj "0.0"))
;; Keywords: git tools vc
;; URL: https://codeberg.org/ZeniesQis/rrepo-fj.git
;; Version: 0.22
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

;; This is an integration with the FJ package for Forejo. This allows
;; Rrepo to invoke FJ in various ways in order to browse the repositories,
;; their issues and pulls, and to create an issue, or a whole new repository
;; if desired. FJ is right there for everything you want to do with Forejo.
;;
;; A small, but very nice addition is to load the readme for a remote
;; repository directly into a buffer. I've always liked this Forejo
;; feature and now it's just a keystroke away in Rrepo. It just a little
;; bit nicer than browsing to the repository if all you want to do is
;; read the Readme.
;;
;; Most of these functions have added new Rrepo command keywords, and
;; have been assigned to the system level commands in Rrepo. This also
;; means that these commands can be easily over-ridden however you might
;; like. These are all `configuration' flavored command functions. They
;; only work with Rrepo's configuration data.
;;
;; In addition, `fj-list-repos' and `fj-repo-create' have been added to the
;; keymap along with all the rest. Jumping to FJ or creating a
;; new remote repository from a name and description is easy to do.
;;
;; In the other direction this package gives a way to jump to
;; `Rrepo-list', or `Rrepo-installed-list'. It also gives a way for FJ
;; to add a repository to Rrepo using the `rrepo-fj-add' function. This makes
;; adding a repository to Rrepo super easy. There is also an over the
;; top function `rrepo-fj-create-add-clone' to Create, add to Rrepo and then
;; have Rrepo clone, a remote repository. This is exactly what I want to
;; do when starting a new project.
;;

;;; Code:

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


;; for rrepo-installed-mode
(rrepo-make-config-cmd-this-func 'rrepo-fj-create-this :create)
(rrepo-make-config-cmd-this-func 'rrepo-fj-list-issues-this :list-issues)
(rrepo-make-config-cmd-this-func 'rrepo-fj-create-issue-this :create-issue)
(rrepo-make-config-cmd-this-func 'rrepo-fj-list-pulls-this :list-pulls)
(rrepo-make-config-cmd-this-func 'rrepo-fj-readme-this :readme)

;; for rrepo-mode
(rrepo-make-config-cmd-func 'rrepo-fj-create :create)
(rrepo-make-config-cmd-func 'rrepo-fj-list-issues :list-issues)
(rrepo-make-config-cmd-func 'rrepo-fj-create-issue :create-issue)
(rrepo-make-config-cmd-func 'rrepo-fj-list-pulls :list-pulls)
(rrepo-make-config-cmd-func 'rrepo-fj-readme :readme)

;; Functions for outside of Rrepo with prompting.
;; I keep wanting to do this when I'm not in rrepo.
;; I'm in magit and realize I forgot...
(rrepo-make-cmd-this-?-func 'rrepo-fj-readme->texi-this-? :readme-texi)

"Add the Elisp package keybinds into the Rrepo maps."
;; Add to the Rrepo installed mode map.
(bind-keys :map rrepo-installed-mode-map
  ("R c" . rrepo-fj-create-this)
  ("R C" . fj-repo-create)
  ("R f" . fj-list-repos)
  ("R i" . rrepo-fj-list-issues-this)
  ("R I" . rrepo-fj-create-issue-this)
  ("R p" . rrepo-fj-list-pulls-this)
  ("R r" . rrepo-fj-readme-this))

(bind-keys :map rrepo-mode-map
  ("R c" . rrepo-fj-create)
  ("R C" . fj-repo-create)
  ("R f" . fj-list-repos)
  ("R i" . rrepo-fj-list-issues)
  ("R I" . rrepo-fj-create-issue)
  ("R p" . rrepo-fj-list-pulls)
  ("R r" . rrepo-fj-readme))

;; I have no idea what to make these.  Ask Mousebot.
;; I think these are the right maps.
;;
;; Move between Rrepo and FJ.
;; Add - add the current FJ repo to Rrepo.
;; Create-add-clone - Create new repo, add it to Rrepo, clone it.

(bind-keys :map fj-generic-map
  ("r a" . rrepo-fj-add-cmd)
  ("r c" . rrepo-fj-create-add-clone)
  ("r i" . rrepo-installed-list)
  ("r r" . rrepo-list))

(bind-keys :map fj-generic-tl-map
  ("r a" . rrepo-fj-add-cmd)
  ("r c" . rrepo-fj-create-add-clone)
  ("r i" . rrepo-installed-list)
  ("r r" . rrepo-list))

;;----------------------------------------------------------Utilities

(defun rrepo-fj-get-repo-of-config (config)
  "Get the repo with the same name as CONFIG.
Retrievs the repos from Forejo and filters them according to the name in
the rrepo CONFIG given."
  (let ((name (alist-get :name config) ))
    (seq-filter
     (lambda (repo)
       (string-match name
                     (alist-get 'name repo)))
     (fj-get-repos))))

(defun rrepo-fj-repo-create (&optional name description)
  "Create a new repo using NAME and DESCRIPTION.
Save its URL to the kill ring.
This is the same as fj-repo-create with optional
name and description."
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
                           (kill-new url))))
    name))


(defun rrepo-fj-get-library ()
  "Interactively add a new configuration.
This does not prompt for clone-args as it is an unusual need.
Use the `rrepo-update-clone-args' function as needed."
  (interactive)
  (let* (( library-name (rrepo-select-library-or-create-new))
         (_ (rrepo-set-current-library library-name)))))


(defun rrepo-fj-check-name (name)
  "Given a NAME, find a naming resolution.
Check if for an existing record, if found offer to
replace, rename or abort. Name must be unique for all
libraries within rrepo."
  (if (< 0 (rrepo-search-libraries name))
      (let ((action
              (completing-read
               (format "A repo with %s already exists" name)
               '(replace rename abort) nil t)))

        (cond
         ((string= action "replace") name)
         ((string= action "rename")
          (rrepo-fj-check-name (string-trim
                        (read-no-blanks-input "New Name: " name))))
         ((string= action "abort") nil)))
    name))


(defun rrepo-fj-make-config (name repo)
  "Given a NAME and a forejo REPO record create a Rrepo configuration."
  (let-alist repo
    (list (cons :name name)
          (cons :url .clone_url)
          (cons :description
            (format "%.60s" .description ))
          (rrepo-select-category-or-create-new)
          (rrepo-read-selection->cons :type
            "Select the Type: "
            rrepo-type-values)
          (cons :clone-backend 'Git))))

;;----------------------------------------------------------Commands

;; FJ modes commands

(defun rrepo-fj-create-add-clone ()
  "A command to create, add to Rrepo, and clone a repository.

Uses Forejo to create the repository, adds it to Rrepo,
then clones it.

For use from within FG modes."
  (interactive)
  (let* ((name (rrepo-fj-repo-create))
         (owner (fj--repo-owner))
         (repo (fj-get-repo name owner))
         (libname (rrepo-fj-get-library))
         (name (rrepo-fj-check-name
                (alist-get :name repo)))
         (config (rrepo-fj-make-config name repo)))
    ;; (fj-repo-add-cmd )
    (rrepo-add-to-library libname config)
    (rrepo-install name)))

(defun rrepo-fj-add-cmd ()
  "Add a FJ repo to Rrepo.
This function gets the current forejo repo record and
adds it to an Rrepo library of your choosing.

For use in a fj list mode.

This function prompts to Choose or create an Rrepo library. Then checks
that library for entries of the chosen repository name. If the name is
found, the choice is given to replace, rename or abort. The
Configuration is created and added to the Rrepo library if all goes
well."
  (interactive)

  ;; check for url in rrepo data.
  ;;  ---- need to do this ----
  ;; Get the repo record for the current repo.

  ;; I'm not sure this is the best way. I just need
  ;; the name, clone_url and description for whatever
  ;; repo is being displayed, or is current.

  ;; Select/create library
  ;; Add config with few prompts.
  ;; Pulling data from the repo record.
  (fj-with-repo-entry
   (let* ((repo-name (fj--repo-name))
          (owner (fj--repo-owner))
          (repo (fj-get-repo repo-name owner))
          (libname (rrepo-fj-get-library))
          (name (rrepo-fj-check-name
                 (alist-get :name repo)))
          (config (rrepo-fj-make-config name repo)))
     (rrepo-add-to-library libname config))))


;; Rrepo commands.
;; These are all rrepo-mode commands. They act upon a config
;; file and need to be registered through the Rrepo command system.

(defun rrepo-fj-create-cmd (config)
  "A Rrepo command to create a new remote repo for CONFIG.
This is for configurations in Rrepo that do not yet have
an existing remote. Information from the Rrepo configuration
is used to create a remote repository with Forejo."
  (let-alist config
    (rrepo-fj-repo-create .:name .:description)))

(defun rrepo-fj-list-issues-cmd (config)
  "A Rrepo command to list-issues for repo in CONFIG."
  (fj-list-issues (rrepo-fj-get-repo-of-config config)))

(defun rrepo-fj-create-issue-cmd (config)
  "A Rrepo command to create an issue for repo in CONFIG."
  (let* ((repo (rrepo-fj-get-repo-of-config config))
         (owner (alist-get 'owner repo)))
    (fj-list-pulls repo owner)
    (fj-issue-compose)
    (setq fj-compose-repo repo
          fj-compose-repo-owner owner)
    (fedi-post--update-status-fields)))

(defun rrepo-fj-list-pulls-cmd (config)
  "A Rrepo command to list pull requests for repo in CONFIG."
 (let* ((repo (rrepo-fj-get-repo-of-config config))
         (owner (alist-get 'owner repo)))
   (fj-list-pulls repo owner)))

(defun rrepo-fj-readme-cmd (config)
  "A Rrepo command to load the remote readme for repo in CONFIG."
  (let* ((repo (rrepo-fj-get-repo-of-config config))
         (owner (alist-get 'owner repo)))
    (fj--repo-readme repo owner)))

;;----------------------------------------------------Assign functions.

;; The made commands we put in our keybinds will use their command key
;; to look up those assigned here to find the function to call. They
;; will pass the path or the configuration depending upon the type of
;; function they are.

;; Assign commands to the rrepo system commands list. They will available
;; in all contexts if not over ridden at a lower level.
;; pass the filename so that rrepo can declare and find the function.

(rrepo-update-sys-commands '(:create . rrepo-fj-create-cmd)
                           "rrepo-fj.el")
(rrepo-update-sys-commands '(:list-issues . rrepo-fj-list-issues-cmd)
                           "rrepo-fj.el")
(rrepo-update-sys-commands '(:create-issue . rrepo-fj-create-issue-cmd)
                           "rrepo-fj.el")
(rrepo-update-sys-commands '(:list-pulls . rrepo-fj-list-pulls-cmd)
                           "rrepo-fj.el")
(rrepo-update-sys-commands '(:readme . rrepo-fj-readme-cmd)
                           "rrepo-fj.el")

(provide 'rrepo-fj)
;;; rrepo-fj.el ends here.
