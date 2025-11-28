;;; rrepo.el --- A manager for your repositories  -*- lexical-binding: t  -*-

;; Author: Erica Lina Qi (Zenie) <EricaLinaQi@posteo.com>
;; Copyright (C) 2025 Erica Lina Qi <EricaLinaQi@posteo.com>
;;
;; Package-Requires: ((emacs "29.1") (magit "4.0") (ag "0.4") (f "0.0") (package-build "4.0.0"))
;; Keywords: git tools vc
;; URL: https://codeberg.org/ZeniesQis/rrepo.git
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

;; Provides a way to track, organize, clone and manage your repositories.
;;
;; Rrepo is a repository manager for many types of version control or
;; urls. It allows for easy organization, cloning, naming, and deleting
;; of repositories. A repository can be ;; browsed, installed, searched,
;; examined, used, version controlled, or even executed in the case of
;; Emacs configurations, Kicad projects and OpenSCAD repos.
;;
;; Rrepo allows you to forget about the details of the repositories you
;; work with and gives you direct access to them in various ways in the
;; same way that `Magit' allows you to forget the details of Git.
;; Everything you might want to know about a repository that you are
;; tracking can be discovered through Rrepo. It is like a library for
;; your repositories.
;;
;; Introduction:
;;
;; Rrepo manages a list of Repository configurations so that they
;; maybe cloned, deleted and used without worries.
;;
;; Rrepo keeps your installed repos in one place so you can easily find
;; them. It categorizes and installs them on disk so that you can be
;; certain of their location should you ever need to look there. Rrepo
;; gives direct access to them without needing to think about it. You
;; can easily clone a repo, look around in it, build it, install it, run
;; it, push it, and delete it. It'll still be in your library of
;; repositories when you want it back again.
;;
;; Rrepo can automatically run a script after cloning, there can also be
;; an update command that can be run at any time. Run search with `ag',
;; get status with `magit' or `VC', explore with `Dired', or start an
;; `eshell' on any installed repository.
;;
;; Repos are easy to add interactively, you just need a url and name.
;; The function `rrepo-add-new' can be called directly with `M-x.'
;; The interactive prompting will take you through the rest.
;; Your configurations are kept in a readable data file in your
;; rrepo-home. All configurations will be merged on startup.
;;
;; Once a repository appears in Rrepo's list it can be browsed or
;; installed as you wish.
;; 
;; Clones can be made from any repostory supported by `vc' and `magit.'
;; Additionally, a `URL' method is provided, which is mostly for
;; those random init.el files that people like to share.
;;
;; The modes:
;;
;; Rrepo mode is a derived mode from the tabulate-list mode.
;; All commands are written to obtain the Id/name from the tabulate-list
;; but may also be called directly if provided with a name.
;;
;; There 3 important modes, `rrepo-mode', `rrepo-emacsn-mode' are nearly identical
;; in behavior, `rrepo-emacsn-mode' is for Emacs configurations, and `rrepo-mode'
;; is for all other repositories. The `rrepo-installed-mode' is for all
;; installed repositories, listed by their location name and grouped by
;; category. This is the place to go for exploring and using your
;; repositories. Repositories are grouped by their category.
;;
;; The view between the modes and can be easily toggled with 'v' and
;; 'E'. 'E' will take you to the `rrepo-Emacsn-mode' which is to browse or
;; install the uninstalled Emacs configurations repositories. Browse
;; them with 'b' and install them with 'I', get more info with 'i'.
;; Almost all commands are the same across all three modes.
;;
;; There is a last mode, rrepo-category. This is a list of the categories of
;; all the repos. Categories can be whatever you like. There are already
;; three; `Emacsn' is reserved for the Emacs configurations. `Emacs' is
;; for Emacs and projects directly associated with Emacs that are not
;; Elisp projects. `Elisp' is for Emacs Lisp projects.
;;
;; The views can be filtered by category, status and type.
;; 'f c', 'f s' and 'f t' respectively, 'f C' will clear the filters.
;; 'C' will take you to the `rrepo-category-mode' where additional detail
;; about the categories you've created can be seen as you select them.
;;
;; Categories:
;;
;; Categories have a name, directory, a command argument function, and
;; an exec command for running their repositories, and a description.
;;
;; Rrepo will install repositories under their configuration name by
;; default but they can be installed under any name within `rrepo-home'. They
;; are also automatically placed in their category's relative home. So a
;; typical clone would result in a path
;; /rrepo-home/category/config-name.
;;
;; A repo's real name can also be easily used by sepecifying an empty
;; name at the prompt. Any name you wish is possible, but the default is
;; the configuration's name. This makes it possible to have multiple
;; installations of the same configuration as desired.
;;
;; Emacs configurations:
;;
;; Rrepo provides additional functionalities which cater to the
;; management and use Emacs configurations for exploration,
;; running, development and testing. More than 50 Emacs configurations
;; are included. An attempt has been made to be sure they are current,
;; with good documenation or are at least well written.
;;
;; The most obvious distinction about Emacs configuration repositories
;; is that they can be 'run'. Although the mechanism is not specific to
;; Emacs configurations. It is possible that other types of repositories
;; could be 'run'.
;;
;; Stable, Dev and Test:
;;
;; This is a convenience feature to reduce the resistance to using
;; good developement practices with your Emacs configuration.
;;
;; Rrepo also provides a way of maintaining stable, dev and test
;; installations of your favorite configuration helping to keep
;; unexpected errors to a minimum. Add your Emacs configuration and then
;; set and install it as default with `rrepo-set-and-install-defaults' on
;; 'S'. This will create stable and dev installations of your
;; configuration. Link ~/.emacs.d to the new stable install. Do
;; development work on dev. Once pushed, test it with `rrepo-run-fresh-test'
;; which will make a clean install in test, and run it with debug-init.
;; If all is well, update stable. This avoids surprising and annoying
;; errors on startup of your daily driver.
;;
;; If you like to work on your dev config in a branch you should set
;; the default rrepo-dev-clone-args to point at your branch.
;; Clone args can also be set on a configuration basis for those
;; folks that have multiple branches of their configurations in git.
;;
;; Some configurations like Doom have install and update commands which
;; are also handled with a post clone install-cmd and an update-cmd
;; which can be run at anytime. This also means it is possible to clone
;; and build a repo like tree-sitter with a single command by putting
;; the build command in the repo's install-cmd.
;;
;; Clone backends:
;;
;; If the Clone-backend is Git, `Magit' is used for cloning, if the
;; backend is Url 'url-retrieve' is used, for anything else `VC' is
;; used. The default, if nil is Git. The functions 'rrepo-vc-status' and
;; 'rrepo-vc-status-this' will use `Magit-status', `Dired', and `vc-dir' in
;; accordance with the configuration's clone backend setting.

;; A configuration for a repo can have install and update commands,
;; ie. Doom has 'bin/install' and 'bin/update' for update. After a
;; successful clone, the install command will be run in the the cloned
;; directory. This is also super nice for repositories that have a
;; makefile to set themselves up, or have named themselves poorly and
;; need to be renamed or unpacked before use. It can also be used to
;; build and install a repository automatically.
;;
;; Rrepo keeps a master configuration list which is mostly Emacs
;; configurations and a few Emacs related repositories. Rrepo saves your
;; configurations to a data file in `rrepo--home'. Any configurations that
;; are added with `rrepo-add-new' will be found there. The saved data file is
;; actually your master list. It is a merged list of all configurations
;; even the ones defined in your Emacs configuration.
;;
;; After any operations which modify this list, the default
;; configuration, or the installed configurations, A new data file will
;; be saved to your chosen rrepo-home. This file contains the default, the
;; installations, and your list of configurations. It will be loaded
;; upon startup and merged. Insuring that you will have all your
;; settings preserved between sessions. If there is an update to the
;; package or any of the other sources. Normally the local values will
;; prevail in the case of a conflict, but that can be controlled with
;; the variable `rrepo-local-configuration-duplicates-win' which defaults to
;; t.
;;
;; In your configuration, you will likely have your most important
;; repostories et in `rrepo-user-configurations'. The configurations that are
;; held there are added at the front, after the others have been merged.
;; The list is then deduped and sorted. insuring your configurations
;; always 'win'.
;;
;; Useful interactive functions:
;;
;; Aside from the modes, some of the functions that are used within the
;; modes can be used interactively from `M-x' or a keybinding. These `?'
;; functions are simply interactive wrappers for their counterparts who
;; cannot have a completing-read in order to preserve nice behavior.
;; Most of these functions take an `install-id', ie. the installation
;; name, will present a list of installed repositories to act upon.

;; - `rrepo-add-new'          - Add a new repository configuration.
;; - `rrepo-ag-this-?'        - Search a repository with Ag.
;; - `rrepo-dired-this-?'     - Open Dired
;; - `rrepo-eshell-this-?'    - Open an eshell
;; - `rrepo-vc-status-this-?' - Open magit-status, vc-dir or Dired.
;; - `rrepo-update-this-?'    - Run the repository's update command.
;; - `rrepo-run-emacs'        - Run Emacs on an Emacs configuration repository.
;; - `rrepo-readme-pkg-texi-here' - Convert the README.org into
;;                             <package-name>.texi.
;; - `rrepo-run-fresh-test'       - Get a fresh clone of the default Emacs
;;                             configuration and run a smoke test.
;; - `rrepo-update-dev'     - Run the update command on the default
;;                       dev installation..
;; - `rrepo-update-stable'  - Run the update command on the default
;;                       stable installation.

;; These are all in the keymap `rrepo-map'. The prefix key for the map is defined
;; in the variable `rrepo-prefix-key'

;; Emacs Lisp Packages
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


;; Getting Started:

;;  All that you should need to use rrepo is here, modify to suit.

;;  (require 'rrepo)

;; By default rrepo-home is set to ~/projects. You can use setq to change it
;; to be whatever you like.

;; (setq rrepo-home "~/My-Rrepo-home-dir")

;; You may wish to add some categories.
;; Additionally you can add your own repositories by creating
;; a list of them the variable rrepo-user-configurations.

;; ;; add your categories.
;; ;; Emacsn, Emacs, and Elisp are defaults.
;; (rrepo-add-to-categories
;;  '(((:name . Clojure)
;;     (:dir . "Clojure")
;;     (:description . "Clojure projects."))

;;    ((:name . System)
;;     (:dir . "System")
;;     (:description . "My dot files and stuff."))

;;    ((:name . Play)
;;     (:dir . "Play")
;;     (:description . "My code for fun."))

;;    ((:name . Documents)
;;     (:dir . "Documents")
;;     (:description . "My dossiers, music, writing and publishing stuff."))))

;; (setq rrepo-user-configurations
;;       '(((:name . xmonad-setup)
;;          (:url . "https://codeberg.org/ZeniesQis/xmonad-setup.git")
;;          (:type . personal)
;;          (:status . works)
;;          (:category . System)
;;          (:clone-backend . Git)
;;          (:install-cmd . "")
;;          (:description . "Zenies Xmonad config")
;;          (:note . ""))
;;
;;         ;; This is built in to the Emacs list but it's a good example.
;;
;;         ((:name . Zenies)
;;          (:url . "https://codeberg.org/ZeniesQis/Zenies-emacs.git")
;;          (:type . personal)
;;          (:status . works)
;;          (:category . Emacsn)
;;          (:clone-backend . "Git")
;;          (:install-cmd . "make install")
;;          (:update-cmd . "make update-all")
;;          (:clone-args . "")
;;          (:description . "Zenies evil meow configuration")
;;          (:note . "Also with perspectives, lots of display-alist"))

;;         ((:name . dotfiles)
;;          (:url . "git@codeberg.org:ZeniesQis/dotfiles.git")
;;          (:type . personal)
;;          (:status . works)
;;          (:category . System)
;;          (:description . "my dotfiles and shell scripts")
;;          (:note . "more")) )))
;;
;; ;; Make sure everything is loaded.
;;
;; (rrepo-load-data)

;; Once Rrepo is in use, the file rrepo-configurations.el will be saved to
;; rrepo-home. This file contains the default Emacsn category of
;; repositories, and the Emacs category which has the Emacs and and a
;; couple of other Emacs specific repos. The data file will contain your
;; Rrepo home, the rrepo-installations alist and the rrepo-configurations-list. It
;; will be reloaded on startup, over-riding the configurations-list
;; defined in the package.

;; See the manual in `info' or the README for more details and explanation.

;;; Code:


(defgroup rrepo nil
  "*The Rrepo Emacs configuration manager."
  :prefix "rrepo-"
  :group 'emacs
  :group 'applications)

(defvar rrepo-home "~/projects"
  "The home directory for installations.
To install and maintain Emacs configuration installations.
Also the home of the configurations save file.")

(defvar rrepo-test-directory "emacs-batch-compile"
  "The test directory for running clean byte compiles on repositories.
This directory will be placed under the `rrepo-home' directory.

It will be created and destroyed as needed in order to create a clean
Emacs environment with only the packages required by the Emacs Lisp
repository. This will only exist to run a `batch-byte-compile' on the
Emacs Lisp files in the repository.")

(defvar rrepo-batch-test-command-format
  "emacs --init-directory=%s -q --no-site-file -batch -l %s -f batch-byte-compile %s"
  "An Emacs command to run to batch compile on the el files in a project.
It requires three arguments, the init-directory, a file to load and a
list of expanded file names. The `rrepo-test-directory' is created for a
place where this command can be targeted.")

(defvar rrepo-readme-template
  (concat
   "* %s\n%s\n"
   "** Introduction\n"
   "** Overview\n"
   "** Configuration\n"
   "** Modes\n"
   "** Functions\n"
   "** Summary\n"))

(defvar rrepo-readme-template-file nil
  "This file template for the Readme initialization takes precedence.
It should be a format string with a place for the name and description.")

(defvar rrepo-post-new-init-fn 'rrepo-browse-to-acct-of-url
  "Function to call after a new repostory is initalized.
Takes the url of the reository as it's only argument. The default
function asks then browses to the Account extracted from the repository
URL.")

(defvar rrepo-init-repo-commands
  (list (cons 'Git (concat
                    "git init;"
                    "git switch -c main;"
                    "git add *;"
                    "git commit -m \"Initial-commit\";"
                    "git remote add origin %s"))
        (cons 'Hg (concat
                   "hg init;"
                   "hg add *;"
                   "hg commit -m \"Initial-commit\";"))
        (cons 'RCS nil)
        (cons 'CVS nil)
        (cons 'SVN nil)
        (cons 'SCCS nil)
        (cons 'Bzr nil)
        (cons 'Url nil))
  
  "A list of shell commands with values from `vc-handled-backends' as keys.
Used by `rrepo-init-new-repo' to initalize a new repository.")

(defvar rrepo-package-requirements-regex "^;;[ ]*Package-Requires:.*$"
  "The regex used to find package requirements in Emacs Lisp files.")

                                        (defvar rrepo-data-file-name "rrepo-data.el"
                                          "The filename for saved data.
To be stored in \='rrepo-home\=' which contains known configurations and
the current installed list.")

(defvar rrepo-default-emacs-configuration "Gnu"
  "The configuration to be used to create the default system installs.
Note that this is saved to the data file, so there is no reason to
actually set it anywhere. It tends to be a short lived default.
The stable, dev and test installs.")

(defvar rrepo-configurations-list nil
  "The list of configurations as loaded.")

(defvar rrepo-user-configurations nil
  "An additional list to be defined by the user.
This is to make it easy to add in Personal repositories as
you wish. These will be saved along with the rest, but are put
at the front of all the lists, so in the case of duplicates or
change conflicts, these always win as the list is deduped on load.")

(defvar rrepo-empty-string-for-remq ""
  "Don't change this.")

(defvar rrepo-configurations nil
  "The alist of configurations by name.")

(defvar rrepo-buffer nil
  "The current rrepo buffer, if any.")

(defvar rrepo-installed-buffer-name "*rrepo-installed*"
  "The buffer name for shell commands.")

(defvar rrepo-categories-buffer-name "*rrepo-categories*"
  "The buffer name for shell commands.")

(defvar rrepo-buffer-name "*rrepo*"
  "The buffer name for shell commands.")

(defvar rrepo-work-buffer "*rrepo-work*"
  "A work buffer for working with files and whatnot.
Specifically used for finding package requirements in Emacs Lisp files.")

(defvar rrepo-emacsn-buffer-name "*rrepo-emacsn*"
  "The buffer name for shell commands.")

(defvar rrepo-command-buffer-name "*rrepo-command*"
  "The buffer name for shell commands.")

(defvar rrepo-download-buffer-name "*rrepo-download*"
  "The buffer name for url retrieval.
For intermediate use by asynchronous retrieval before
writing to the destination file in the callback function.")

(defvar rrepo-status-values '(unknown works RTM)
  "The list of valid values for configuration status.")

(defvar rrepo-type-values '(personal distro lib exec package elp)
  "The list of valid values for configuration types.")

(defvar rrepo-clone-backends (cons 'Url vc-handled-backends)
  "A list of backends to use for cloning an Emacs configuration.
Url, Git, and the rest. For using the retrieval methods of
\='url-retrieve\=', magit, or vc.")

(defvar rrepo-dev-clone-args nil
  "Args to use for cloning for the dev and test installations.
This allows for setting a dev branch if you like to do your Emacs development
in a branch from your stable configuration. ie. -b my-dev-branch")

(defvar rrepo-installations nil
  "Alist of installations.
The value is a cons of the name and category.")

(defvar rrepo-debug-toggle nil
  "Turn on/off debug for an executeable.
Such as the \='--debug-init\=' option for Emacs executions.")

(defvar rrepo-auto-run nil
  "Turn on/off auto-run for newly cloned repositories.
If \='t\=' the Newly cloned repository will be used for execution of it's
category's exec command as soon as the clone and the install-cmd have
finished. In the case of the Emacsn category this is Emacs.")

(defvar rrepo-show-installed-configs nil
  "A boolean.
Indicates if installed configurations should be shown in `rrepo-mode'.")

(defvar rrepo-type-filter nil
  "The value to filter the configurations by type.
If nil, no filtering is done.")

(defvar rrepo-status-filter nil
  "The value to filter the configurations by status.
If nil, no filtering is done.")

(defvar rrepo-local-configuration-duplicates-win t
  "If true, local configurations take precedence over the package's.
Applies if there is a change conflict between the local configuration
definition and the package definition. To allow the package
configurations to take precedence in change conflicts set to nil.")

(defvar rrepo-categories
  '(((:name . Emacsn)
     (:dir . "Emacsn")
     (:exec-command . "emacs")
     (:exec-format-args-fn . rrepo-format-emacs-command-args)
     (:description . "Emacs configurations."))
    ((:name . Emacs)
     (:dir . "Emacs")
     (:description . "The Emacs and related repositories."))
    ((:name . Elisp)
     (:dir . "Elisp")
     (:description . "Elisp projects.")))
  
  "The categories list.
Add to this as needed. As a default has
only the Emacs configuration repository category.

A Repo Category has a name, description, a home directory, an exec
command, and a function which can format the arguments for the
execution.

If omitted, the directory will be the category name. If there is
no exec command, then executing a repo will have no effect.")

(defvar rrepo-category-filter nil
  "The category of repositories to show.
Has no affect on rrepo-emacsn mode.")

(defvar rrepo-hidden-category 'Emacsn
  "The category of repositories to not show.
Has no affect on rrepo-emacsn mode.")

(defvar rrepo-prefix-key "C-c C-r"
  "Prefix key for a rrepo keymap.")

(require 'tabulated-list)
(require 'map)
(require 'f)
(require 'magit)
(require 'vc)
(require 'url)
(require 'url-parse)
(require 'ag)
(require 'package-build)
(require 'package-recipe-mode)
(require 'ox-texinfo)

(defvar-keymap rrepo-map
  :doc "A keymap of Rrepo actions."
  :name "Rrepo"
  "a" #'rrepo-ag-this-?
  "d" #'rrepo-dired-this-?
  "e" #'rrepo-eshell-this-?
  "n" #'rrepo-add-new
  "r" #'rrepo-readme->pkg-texi-here
  "s" #'rrepo-vc-status-this-?
  "u" #'rrepo-update-this-?
  "E d" #'rrepo-update-dev
  "E r" #'rrepo-run-emacs
  "E s" #'rrepo-update-stable
  "E t" #'rrepo-run-fresh-test)

(when rrepo-prefix-key
  (global-set-key (kbd rrepo-prefix-key) rrepo-map))


;;--------------------------------------------------------------------
;; Saving and loading the local data.
;;--------------------------------------------------------------------
;; By default there are no installations, all original configurations
;; are kept in rrepo-configurations.el which is required below.
;;
;; Once in use the rrepo-installations list and the rrepo-configurations-list
;; are saved locally in rrepo-home. The configurations are saved as a simple
;; list ;; instead of an alist. This is just for simplicity and clarity
;; of data. Internally, all other functionality including saving, is
;; based on rrepo-configurations which an alist with the name as the key.
;; The function rrepo-get-config will retrieve the configuration from the
;; alist in a ready to use configuration alist.

;; Upon rrepo-load-data, the rrepo-configuration-list is transformed into
;; rrepo-configurations which is used for everything else.

(defun rrepo-sort (configurations)
  "Sort a list of CONFIGURATIONS into Alphabetical order by name."
  (sort
   (cl-sort configurations #'string-lessp :key #'car)
   :key (lambda (x) (alist-get :category (cddr x)))))

(defun rrepo-sort-installs (installations)
  "Sort a list of INSTALLATIONS.
Sorts in Alphabetical order by category and location name."
  ;; Need the dash to be sure its sorted by category and name.
  (sort (sort installations)
        :key (lambda (x) (format "%s-%s" (caddr x) (car x)))))

(defun rrepo-refresh-and-save ()
  "Refresh the buffer and save the data."
  (interactive)
  
  (when (string-match "rrepo" (buffer-name (current-buffer)))
    (tabulated-list-print t))
  (rrepo-save-data))

(defun rrepo-save-file-name ()
  "Build the save-file name with path to `rrepo-home'."
  (file-name-concat rrepo-home rrepo-data-file-name))

(defun rrepo-insert-config (config)
  "Extract a key from CONFIG for \='map-insert\='.
Use the name as the key and config as the value
to insert them into the `rrepo-configurations' alist."
  (map-insert rrepo-configurations
              (alist-get :name config)
              config))

(defun rrepo-make-configuration-cons (config)
  "Make a cons of the CONFIG name and the CONFIG."
  (cons (alist-get :name config) config))

(defun rrepo-remove-dups (configurations)
  "Reduce the CONFIGURATIONS to remove the duplicates.
The entries from the package lose to the local entries.

This is only necessary for the entries that have been modified
locally or within the package between releases.

ie. If someone has added a note, or changed the status or anythig else
in their local data. Or likewise in the master configurations list
in the package.  They have the same name, but their contents are
technically different in some way.

This assumes that someone who has changed their data would like to keep
it that way."
  (reverse
   (seq-reduce
    (lambda (x y) (if (not (equal (car (seq-first x)) (car y)))
                 (append (list y) x)
               x))
    (seq-rest configurations)
    (list (seq-first configurations)))) )

(defun rrepo-read-configuration-data ()
  "The find the configuration data on the load path and read it.
This just loads the rrepo-configurations-master-init.el into a buffer
and reads it."
  (read (with-temp-buffer
	  (insert-file-contents
           (locate-file "rrepo-configurations-master-init.eld"
                        load-path))
          (buffer-string))))

(defun rrepo-load-data ()
  "Load the configuration data on startup or use built-in data.
Appends the local configurations-list to the package's
configurations-list, and deletes the duplicates.
Takes a simple list of alists and creates an alist of alists
for easier lookup by name.

Configurations which have change conflicts between the packages
configuration list and the local will be resolved by letting the local
configuration win, according to the setting of
\='rrepo-local-configuration-duplicates-win\='."
  (interactive)
  
  ;; Load the default configurations-list. - Melpa didn't like
  ;; the setq over there. So we bypass the require by loading
  ;; it as data into a buffer that we then read.
  ;; 
  ;; This lets it be pure data and its loaded here.
  ;; The data-file needed a more unique name.
  ;;
  ;; locate the data file on the load-path and load it into
  ;; configuration list. This way the data file doesn't have
  ;; a setq in it.

  (setq rrepo-configurations-list (rrepo-read-configuration-data))


  (let ((master-list rrepo-configurations-list))
    ;; If there is a list of configurations in the home dir, load that.
    (when (f-file? (rrepo-save-file-name))
      (load (rrepo-save-file-name)))

    ;;De-dup the combined lists. if there are changes between the master
    ;;list and the local list, there will remain 2 records, which must
    ;;be resolved for their differences.
    ;;Personally added configurations win over everything.
    (let ((deduped (delete-dups
                    (append rrepo-user-configurations
                            (if rrepo-local-configuration-duplicates-win
                                (append rrepo-configurations-list
                                        master-list)
                              (append master-list
                                      rrepo-configurations-list) ))) ))
      
      ;; Make the configurations list and remove the configurations with
      ;; change conflicts, The order the lists were appended determines
      ;; the winner in the conflict.
      (setq rrepo-configurations
            (rrepo-remove-dups
             (rrepo-sort (mapcar #'rrepo-make-configuration-cons
                            deduped)))))))

(defun rrepo-format-install (install-rec)
  "Format a single INSTALL-REC ord as a string to be written to the save file.
Quoting values inside requires rebuilding them from the ground up.
So its install-name, name, category, and installation path."
  (format "(\"%s\" %s %s \"%s\")"
          (car install-rec)
          (cadr install-rec)
          (caddr install-rec)
          (cadddr install-rec)))

(defun rrepo-format-installations ()
  "Create a formatted string of the installations list.
To be used in a setq in the save-file."
  (mapconcat (lambda (x) (rrepo-format-install x))
             (rrepo-sort rrepo-installations) "\n"))

(defun rrepo-format-config-cons (property)
  "Format a configuration PROPERTY with quotes or not.
Name, status, and type are single words and are fine without
quotes. It's probably only aesthetic but I like pretty data."
  (let ((pname (car property))
        (pval (cdr property)))
    (if (or (eq pname :name)
            (eq pname :status)
            (eq pname :clone-backend)
            (eq pname :category)
            (eq pname :type))
        
        (format "(%s . %s)"
                pname pval)
      
      (format "(%s . \"%s\")"
              pname pval ))))

(defun rrepo-format-config (config)
  "Format a single CONFIG uration as a string.
To be written to the save file. Quoting values inside requires
rebuilding them from the ground up."
  (concat "("
          (mapconcat #'rrepo-format-config-cons
                     (cdr config) "\n")
          ")"))

(defun rrepo-format-configurations ()
  "Create a formatted string of the configurations.
To be used in created a save file for the data."
  (mapconcat #'rrepo-format-config
             (rrepo-sort rrepo-configurations) "\n"))

(defun rrepo-format-setq-list (name fn)
  "Format a setq NAME for a stringified list of things, given by FN."
  (concat
   (format
    "(setq %s \n'(" name)
   (funcall fn)
   "\n))\n\n"))

(defun rrepo-save-data ()
  "Save the configurations data for the session.
Create a simple list of alists to reload again."
  (interactive)
  (with-temp-file (rrepo-save-file-name)
    (insert
     (format
      ";;; %s --- The rrepo configurations  -*- lexical-binding:t -*-\n"
      rrepo-data-file-name)
     ";;; Commentary: The save file for rrepo configurations.\n"
     ";;; Code:\n"

     (format "(setq rrepo-default-emacs-configuration '%s)\n"
             rrepo-default-emacs-configuration)
     
     (rrepo-format-setq-list "rrepo-installations" #'rrepo-format-installations)
     
     (rrepo-format-setq-list "rrepo-configurations-list" #'rrepo-format-configurations)

     (format
      "(provide \'%s)\n" (file-name-base rrepo-data-file-name))
     (format
      ";;; %s ends here." rrepo-data-file-name))))

(defun rrepo-setup ()
  "Ensure the `rrepo-home' directory exists and install Gnu if nothing else."
  (interactive)
  (when (not (f-directory? rrepo-home))
    (make-directory rrepo-home)))

;;--------------------------------------------------------------------
;; Load the configurations.
;; --------------------------------------------------------------------
;; Load the master configurations list and save list in rrepo-home if there
;; is one. This loads the local installations alist and the local
;; configuration-list over-riding the require above. Create the
;; rrepo-configurations alist from rrepo-configurations-list. The data is all
;; merged and ready in Rrepo-configurations after this.
(rrepo-load-data)

;;--------------------------------------------------------------------
;; helper functions for various things.
;;--------------------------------------------------------------------

(defun rrepo-get-attr-from-named (name attr-name)
  "Get the ATTR-NAME value from configuration with NAME."
  (rrepo-get-attr attr-name (rrepo-get-config name)))

(defun rrepo-get-attr (name config)
  "Retrieve the attribute with keyword NAME from CONFIG."
  (alist-get name config))

(defun rrepo-get-config (name)
  "Get the configuration record for NAME."
  (alist-get name rrepo-configurations))

(defun rrepo-get-config-from-name (name)
  "Get a configuration from its NAME.
There should only be one. If not, its the first one."
  (cdar
   (rrepo-get-configs-kv :name name rrepo-configurations)))

(defun rrepo-get-config-from-url (url)
  "Get a configuration from its URL.
There should only be one. If not, its the first one."
  (cdar
   (rrepo-get-configs-kv :url url rrepo-configurations)))

(defun rrepo-get-id (&optional name)
  "Use NAME, otherwise get the id from the tabulated-list."
  (or name (tabulated-list-get-id)))

(defun rrepo-get-config-category (name)
  "Retrieve the repo category for the configuration with NAME."
  (alist-get :category (rrepo-get-config name)))

(defun rrepo-get-install-key-for-id (&optional name install-id)
  "Optionally takes NAME or INSTALL-ID, the installation key.
to find the path from the installation entry.

By default uses the configuration key at the current position.
Will use NAME if given.

Does whatewer it can to find an installation location key."
  (let* ((name (rrepo-get-id name)))
    (or install-id
        (rrepo-get-install-location name))))

(defun rrepo-get-path-for-id (&optional name install-id)
  "Optionally takes NAME or INSTALL-ID, the installation key.
to find the path from the installation entry."
  (rrepo-installation-path
   (rrepo-get-install-key-for-id name install-id)))

;;--------------------------------------------------------------------
;; Helpers for installations.
;;--------------------------------------------------------------------

(defun rrepo-install->config-name (&optional install-id)
  "Get the configuration name for the current INSTALL-ID.
If install-id is empty ask the tabulated list for the id."
  (let* ((install-id
          (format "%s"
                  (or install-id
                      (tabulated-list-get-id)))))
    
    (cadr (assoc install-id rrepo-installations))))

(defun rrepo-install->config (&optional install-id)
  "Get the configuration for the current INSTALL-ID."
  (rrepo-get-config (rrepo-install->config-name install-id)))

(defun rrepo-get-installation-category (install-id)
  "Retrieve the category from the installation record by INSTALL-ID."
  (caddr (assoc install-id rrepo-installations)))

(defun rrepo-installation-path (install-id)
  "Retrieve the installation path for the INSTALL-ID."
  (cadddr (assoc install-id rrepo-installations)))

(defun rrepo-path-end (path)
  "Given a PATH return the very last name.
Works on directory or file paths unlike \='file-name-base\='."
  (car
   (remq rrepo-empty-string-for-remq
         (reverse
          (file-name-split path)))) )

(defun rrepo-make-install-path (category relative-dir)
  "Concatenate `rrepo-home' the CATEGORY path and RELATIVE-DIR.
This creates a full installation path."
  (when relative-dir
    (file-name-concat rrepo-home
                      (rrepo-get-category-directory category)
                      relative-dir)))

(defun rrepo-get-installation-dirs (name)
  "Get a list of all the installation locations for NAME."
  (map-keys (rrepo-get-installations name)))

(defun rrepo-get-installations (name)
  "Get a list of all the installation records for NAME."
  (map-filter (lambda (_ v) (equal (car v) name))
              rrepo-installations))


;;--------------------------------------------------------------------
;; Filtering configurations
;;--------------------------------------------------------------------

(defun rrepo-get-configs-kv (key value configurations)
  "Get a list of CONFIGURATIONS with VALUE for KEY."
  (map-filter (lambda (_ v)
                (equal value (alist-get key v)))
              configurations))

(defun rrepo-rm-configs-kv (key value configurations)
  "Get a list of CONFIGURATIONS with VALUE for KEY."
  (map-filter (lambda (_ v)
                (not (equal value (alist-get key v))))
              configurations))

(defun rrepo-set-type-filter ()
  "Set the type filter value and refresh."
  (interactive)
  (setq rrepo-type-filter
        (let ((type (completing-read
                     "Filter Type: "
                     (append rrepo-type-values
                             '(ALL))
                     nil t)))
          
          (if (equal type "None")
              nil
            (intern type))))
  (tabulated-list-print t))

(defun rrepo-set-status-filter ()
  "Set the status filter value, and refresh."
  (interactive)
  (setq rrepo-status-filter
        (let ((stat  (completing-read
                      "Filter Status: "
                      (append rrepo-status-values
                              '(ALL))
                      nil t)))
          
          (if (equal stat "None")
              nil
            (intern stat))))
  (tabulated-list-print t))

(defun rrepo-set-category-filter ()
  "Set the category filter value, and refresh.
Presents a selection list of known categories plus ALL. if ALL is
selected, the `rrepo-category-filter' value is set to nil."
  (interactive)
  (setq rrepo-category-filter
        (let ((cat
               (completing-read
                "Choose category:"
                (append (rrepo-get-category-names)
                        '(ALL))
                nil t)))
          
          (if (equal cat "ALL")
              nil
            (intern cat))))
  (tabulated-list-print t))

(defun rrepo-set-hidden-category ()
  "Set the hidden category filter value, and refresh.
Presents a selection list of known categories plus ALL. if ALL is
selected, the `rrepo-hidden-category' value is set to nil."
  (interactive)
  (setq rrepo-hidden-category
        (let ((cat
               (completing-read "Choose category:"
                                (append (rrepo-get-category-names)
                                        '(None))
                                nil t)))
          (if (equal cat "None")
              nil
            (intern cat))))
  (tabulated-list-print t))

(defun rrepo-clear-filters ()
  "Clear the type and status-filter-values and refresh."
  (interactive)
  (setq rrepo-type-filter nil
        rrepo-status-filter nil
        rrepo-category-filter nil)
  (tabulated-list-print t))

(defun rrepo-filter (configurations &optional category ignore-hidden)
  "Filter the CONFIGURATIONS by CATEGORY, type and status filter values.
CATEGORY is as given or the value set in `rrepo-category-filter'.
If IGNORE-HIDDEN is true will ignore the value of `rrepo-hidden-category'.
Uses the values as set in \='emacs-type-filter\=' and
\='rrepo-status-filter\=' to filter the configurations given."
  (rrepo-filter-hidden-category
   (if ignore-hidden
       nil
     rrepo-hidden-category)
   (rrepo-filter-by-category
    (or category rrepo-category-filter)
    (rrepo-filter-by-type-and-status
     rrepo-type-filter rrepo-status-filter
     configurations))))

(defun rrepo-filter-by-type-and-status (type status configurations)
  "Filter the given CONFIGURATIONS by the TYPE and STATUS given.
If TYPE or STATUS is nil, that filter passes."
  (rrepo-filter-by-type
   type
   (rrepo-filter-by-status
    status
    configurations)))

(defun rrepo-filter-by-type (value configurations)
  "Filter CONFIGURATIONS by the type VALUE given.
if nil, the filter is passed through."
  (if value
      (rrepo-get-configs-kv :type value configurations)
    configurations))

(defun rrepo-filter-by-status (value configurations)
  "Filter CONFIGURATIONS by the status VALUE given.
if nil, the filter is passed through."
  (if value
      (rrepo-get-configs-kv :status value configurations)
    configurations))

(defun rrepo-filter-by-category (value configurations)
  "Filter CONFIGURATIONS by the category VALUE given.
if nil, the filter is passed through."
  (if value
      (rrepo-get-configs-kv :category value configurations)
    configurations))

(defun rrepo-filter-hidden-category (value configurations)
  "Filter CONFIGURATIONS by the category VALUE given.
if nil, the filter is passed through."
  (if value
      (rrepo-rm-configs-kv :category value configurations)
    configurations))

;;--------------------------------------------------------------------
;; Filtering installations.
;;--------------------------------------------------------------------

(defun rrepo-filter-installations-by-category (install-rec)
  "Test the category in INSTALL-REC against `rrepo-category-filter'.
Returns all records if the category-filter is nil."
  (if rrepo-category-filter
      (if (equal (caddr install-rec) rrepo-category-filter)
          install-rec
        nil)
    install-rec))

(defun rrepo-filter-installations (installations)
  "Filter the given INSTALLATIONS by the value of `rrepo-category-filter'."
  (remq nil
        (mapcar #'rrepo-filter-installations-by-category
                installations)))

(defun rrepo-uninstalled-configurations ()
  "Return a list of uninstalled configurations."
  (map-filter (lambda (k _) (not (rrepo-is-installed k)))
              rrepo-configurations))

(defun rrepo-installed-yn (name)
  "Give a Y or n if configuration NAME is installed or not."
  (if (rrepo-is-installed name)
      "Y" "n"))

;; or perhaps a yes/no... I dunno
(defun rrepo-is-installed (name)
  "Just see if there is NAME in the `rrepo-installations' list."
  (> (length (rrepo-get-installations name)) 0))

(defun rrepo-toggle-show-installed ()
  "Toggle the value of `rrepo-show-installed-configs' and refresh."
  (interactive)
  (setq rrepo-show-installed-configs (not rrepo-show-installed-configs))
  (tabulated-list-print t))

(defun rrepo-get-install-location (&optional name install-id)
  "Get the configuration install INSTALL-ID for NAME if given.
Defaults to INSTALL-ID if given. This default happens in the installed
configurations code path where directory is known before name. Retrieves
NAME from the current configuration if not given.

Failing all else, presents a list of installation names to choose
from. Returns nil if there are none."
  
  (let* ((name (rrepo-get-id name))
         (installations (rrepo-get-installation-dirs name)))

    (if (rrepo-is-installed name)
        (cond
         (install-id install-id)
         ((= (length installations) 1) (car installations))
         ((> (length installations) 1)
          ;; prompt with list in mini-buffer
          (completing-read
           (format "Choose Installation location of %s: " name)
           installations nil t))
         (t nil))
      (rrepo-choose-installation))))

(defun rrepo-choose-installation ()
  "Prompt for an installation.
Presents a selection list of installed configurations for the current
category if set. Returns the directory in `rrepo-home' or nil if no installed
Configurations exist."
  (if (> (length rrepo-installations) 0)
      (completing-read
       "Choose Installation:"
       (map-keys
        (rrepo-filter-installations rrepo-installations))
       nil t)
    (progn
      (message "No configurations are installed.")
      nil)))

(defun rrepo-categories-of-installations ()
  "Return a list of installed categories."
  (delete-dups (mapcar 'caddr rrepo-installations)))

(defun rrepo-installations-in-category (category)
  "Return a list of rrepo installation names in CATEGORY."
  (mapcar 'car
          (seq-filter (lambda (installation)
                        (equal category (caddr installation)))
                      rrepo-installations)))

;;--------------------------------------------------------------------
;; The Rrepo Buffer and mode
;;--------------------------------------------------------------------

(defvar-keymap rrepo-mode-map
  :doc "Local keymap for Rrepo mode buffers."
  :parent tabulated-list-mode-map
  "a" #'rrepo-ag
  "A" #'rrepo-toggle-auto-run
  "b" #'rrepo-browse
  "d" #'rrepo-dired
  "D" #'rrepo-toggle-debug
  "e" #'rrepo-eshell
  "E" #'rrepo-emacsn-list
  "I" #'rrepo-install
  "i" #'rrepo-info
  "k" #'rrepo-remove
  "u" #'rrepo-uninstall
  "n" #'rrepo-add-new
  "N" #'rrepo-init-new-repo
  "r" #'rrepo-run
  "R" #'rrepo-run-installed
  "s" #'rrepo-vc-status
  "v" #'rrepo-installed-list
  "V" #'rrepo-toggle-show-installed
  ;; filtering
  "f c" #'rrepo-set-category-filter
  "f C" #'rrepo-clear-filters
  "f h" #'rrepo-set-hidden-category
  "f s" #'rrepo-set-status-filter
  "f t" #'rrepo-set-type-filter
  ;; update attributes.
  "U a" #'rrepo-update-clone-args
  "U c" #'rrepo-update-clone-backend
  "U C" #'rrepo-update-category
  "U d" #'rrepo-update-description
  "U i" #'rrepo-update-install-cmd
  "U n" #'rrepo-update-note
  "U s" #'rrepo-update-status
  "U t" #'rrepo-update-type
  "U U" #'rrepo-update-update-cmd
  "U u" #'rrepo-update-url)

(define-derived-mode rrepo-mode
  tabulated-list-mode "rrepo"
  "The rrepo mode for managing your repositories.
Displays a list of repositories so that they may be browsed, installed,
uninstalled, run, and explored.

Provides a method of maintaining stable and development installs of your
favorite configuration, and to run a fresh test install of it from git
using --debug-init before commiting to an update of your stable
installation."
  "Major mode for rrepo."
  (setq-local tabulated-list-format
              ;;(name width sort . props)
              [("name" 14 nil)
               ("category" 8 nil)
               ("type" 8 nil)
               ("description" 45 nil)
               ;; ("note" 15 nil)
               ("inst" 1 nil)])
  (setq-local tabulated-list-entries #'rrepo-format-entries)
  (setq tabulated-list-padding 2
        tabulated-list-sort-key (cons "name" nil))
  (tabulated-list-init-header))

(defun rrepo-format-entries ()
  "Make a list of ids and fields in the tabulated list format."
  ;; (name (name type status description note installed))
  ;;(rrepo-sort)
  (mapcar #'rrepo-config-to-row
          (rrepo-sort (rrepo-filter  (if rrepo-show-installed-configs
                                         rrepo-configurations
                                       (rrepo-uninstalled-configurations))))))

(defun rrepo-config-to-row (config)
  "Reshape the configuration given in CONFIG into a formatted row.
First comes the ID, then the list of field data strings."
  (let-alist config
    (list .:name
          (vector
           (rrepo-propertize :name "%-14s" .:name)
           (rrepo-propertize :category "%-8s" .:category)
           (rrepo-propertize :type "%-8s"  .:type)
           (rrepo-propertize :description "%-45s"
            (if (> (length .:description) 0)
                .:description
              "No Description"))
           ;; (rrepo-propertize :note "%-15s" (or .:note " "))
           (rrepo-propertize :installed-yn "%s" (rrepo-installed-yn .:name))))))

(defun rrepo-list ()
  "The listing command to show a buffer of rrepo configurations.
Should create or switch to a buffer, turn on the
  derived mode, specify the tabulated data, and finally call
  \"tabulated-list-print\" to populate the buffer."
  (interactive)
  (switch-to-buffer (get-buffer-create rrepo-buffer-name))
  (rrepo-mode)
  (use-local-map rrepo-mode-map)
  (tabulated-list-print))

;;--------------------------------------------------------------------
;; The Rrepo Emacsn Buffer and mode
;;--------------------------------------------------------------------

(defvar-keymap rrepo-emacsn-mode-map
  :doc "Local keymap for Rrepo emacsn mode buffers."
  :parent tabulated-list-mode-map
  "a" #'rrepo-ag
  "A" #'rrepo-toggle-auto-run
  "b" #'rrepo-browse
  "d" #'rrepo-dired
  "D" #'rrepo-toggle-debug
  "e" #'rrepo-eshell
  "E" #'rrepo-list
  "I" #'rrepo-install
  "i" #'rrepo-info
  "k" #'rrepo-remove
  "u" #'rrepo-uninstall
  "n" #'rrepo-add-new
  "N" #'rrepo-init-new-repo
  "r" #'rrepo-run
  "R" #'rrepo-run-installed
  "s" #'rrepo-vc-status
  "S" #'rrepo-set-and-install-defaults
  "t" #'rrepo-run-fresh-test
  "v" #'rrepo-installed-list
  "V" #'rrepo-toggle-show-installed
  ;; filtering
  "f C" #'rrepo-clear-filters
  "f s" #'rrepo-set-status-filter
  "f t" #'rrepo-set-type-filter
  ;; update attributes.
  "U a" #'rrepo-update-clone-args
  "U c" #'rrepo-update-clone-backend
  "U C" #'rrepo-update-category
  "U d" #'rrepo-update-description
  "U i" #'rrepo-update-install-cmd
  "U n" #'rrepo-update-note
  "U s" #'rrepo-update-status
  "U t" #'rrepo-update-type
  "U U" #'rrepo-update-update-cmd
  "U u" #'rrepo-update-url)

(define-derived-mode rrepo-emacsn-mode
  tabulated-list-mode "rrepo-emacsn"
  "The rrepo mode for exploring new Emacs configurations.
Displays a list of Emacs configurations so that they may be browsed,
installed, uninstalled, run, and explored.

Unlike `rrepo-mode', this mode shows only Emacsn repositories. rrepo mode can
show whatever it wants. Type and status are displayed here, as they are
much more useful for Emacs configurations Than the usual repositories.

Provides a method of maintaining stable and development installs of your
favorite configuration, and to run a fresh test install of it from git
using --debug-init before commiting to an update of your stable
installation."
  "Major mode for rrepo."
  (setq-local tabulated-list-format
              ;;(name width sort . props)
              [("name" 14 nil)
               ("type" 8 nil)
               ("status" 7 nil)
               ("description" 45 nil)
               ;; ("note" 15 nil)
               ("inst" 1 nil)])
  (setq-local tabulated-list-entries #'rrepo-format-emacsn-entries)
  (setq tabulated-list-padding 2
        tabulated-list-sort-key (cons "name" nil))
  (tabulated-list-init-header))

(defun rrepo-format-emacsn-entries ()
  "Make a list of ids and fields in the tabulated list format.
Filter by the Emacsn category only."
  ;; (name (name type status description note installed))
  ;;(rrepo-sort)
  (mapcar #'rrepo-emacsn-config-to-row
          (rrepo-sort
           (rrepo-filter (if rrepo-show-installed-configs
                        rrepo-configurations
                      (rrepo-uninstalled-configurations))
                    'Emacsn t))))

(defun rrepo-emacsn-config-to-row (config)
  "Reshape the configuration given in CONFIG into a formatted row.
First comes the ID, then the list of field data strings."
  (let-alist config
    (list .:name
          (vector
           (rrepo-propertize :name "%-14s" .:name)
           (rrepo-propertize :type "%-8s"  .:type)
           (rrepo-propertize :status "%-7s" .:status)
           (rrepo-propertize :description "%-45s"
            (if (> (length .:description) 0)
                .:description
              "No Description"))
           ;; (rrepo-propertize :note "%-15s" (or .:note " "))
           (rrepo-propertize :installed-yn "%s" (rrepo-installed-yn .:name))))))

(defun rrepo-emacsn-list ()
  "The listing command to show a buffer of rrepo configurations.
Should create or switch to a buffer, turn on the
  derived mode, specify the tabulated data, and finally call
  \"tabulated-list-print\" to populate the buffer."
  (interactive)
  (switch-to-buffer (get-buffer-create rrepo-emacsn-buffer-name))
  (rrepo-emacsn-mode)
  (use-local-map rrepo-emacsn-mode-map)
  (tabulated-list-print))

;;--------------------------------------------------------------------
;; The Rrepo installed Buffer and installed-mode
;;--------------------------------------------------------------------

(defvar-keymap rrepo-installed-mode-map
  :doc "Local keymap for rrepo installed mode buffers."
  :parent tabulated-list-mode-map
  "a" #'rrepo-ag-this
  "A" #'rrepo-toggle-auto-run
  "b" #'rrepo-browse-this
  "C" #'rrepo-category-list
  "d" #'rrepo-dired-this
  "D" #'rrepo-toggle-debug
  "e" #'rrepo-eshell-this
  "E" #'rrepo-emacsn-list
  "i" #'rrepo-installation-info
  "I" #'rrepo-info-this
  "n" #'rrepo-add-new
  "r" #'rrepo-run-this
  "s" #'rrepo-vc-status-this
  "S" #'rrepo-set-this-and-install-defaults
  "t" #'rrepo-run-fresh-test
  "u" #'rrepo-uninstall-this
  "R" #'rrepo-update-this
  "v" #'rrepo-list
  "V" #'rrepo-emacsn-list
  ;; leave 'p' for perspective on repo.
  "P r" #'rrepo-create-recipe-for-this
  "P c" #'rrepo-compile-checkdoc-this
  "P t" #'rrepo-readme->pkg-texi-this
  "P b" #'rrepo-batch-compile-this
  ;; filtering
  "f c" #'rrepo-set-category-filter
  "f C" #'rrepo-clear-filters
  "f h" #'rrepo-set-hidden-category
  "f s" #'rrepo-set-status-filter
  "f t" #'rrepo-set-type-filter
  ;; update the configuration
  "U a" #'rrepo-update-this-clone-args
  "U c" #'rrepo-update-this-clone-backend
  "U C" #'rrepo-update-this-category
  "U d" #'rrepo-update-this-description
  "U i" #'rrepo-update-this-install-cmd
  "U U" #'rrepo-update-this-update-cmd
  "U n" #'rrepo-update-this-note
  "U s" #'rrepo-update-this-status
  "U t" #'rrepo-update-this-type
  "U u" #'rrepo-update-this-url)

(define-derived-mode rrepo-installed-mode
  tabulated-list-mode
  "rrepo-installed"
  "Major mode listing of the locally installed rrepo in `rrepo-home'.

Provides a more succinct interface listing installed repos by
install id/sub-directory rather than configuration name allowing for
direct interaction with installed configurations."
  (setq-local tabulated-list-format
              ;;(name width sort . props)
              [("Location" 14 nil)
               ("Name" 14 nil)
               ("Category" 10 nil)
               ("Description" 45 nil)])
  
  (setq-local tabulated-list-entries #'rrepo-format-installed-entries)
  (setq tabulated-list-padding 2
        tabulated-list-sort-key (cons "Location" nil))
  (tabulated-list-init-header))

(defun rrepo-format-installed-entries ()
  "Return a list of ids and fields in the tabulated list format.
Sorts by category and location name."
  ;; (name (name type status description note installed))
  (mapcar #'rrepo-installed-config-to-row
          (rrepo-sort-installs
           (rrepo-filter-installations rrepo-installations))))

(defun rrepo-installed-config-to-row (installation)
  "Reshape the configuration given in INSTALLATION into a formatted row.
First comes the ID, then the list of field data strings."
  (let ((description (alist-get :description
                       (rrepo-get-config (cadr installation)))))
    (list (car installation)
          (vector
           (rrepo-propertize :location "%-14s" (car installation))
           (rrepo-propertize :name "%-14s" (cadr installation))
           (rrepo-propertize :category "%-10s" (caddr installation))
           (rrepo-propertize :description "%-45s"
            (if (> (length description) 0)
                description
              "No Description"))))))


(defun rrepo-installed-list ()
  "Show a tabulated mode buffer listing the installed repos."
  (interactive)
  (switch-to-buffer (get-buffer-create rrepo-installed-buffer-name))
  (rrepo-installed-mode)
  (tabulated-list-print))

;;--------------------------------------------------------------------
;; Do things with THIS installation of configuration
;;--------------------------------------------------------------------

(defun rrepo-get-install-rec (install-id)
  "Return the installation record for INSTALL-ID."
  (assoc install-id rrepo-installations))

(defun rrepo-installation-info (&optional install-id)
  "Show all information known about the installation record.
If INSTALL-ID is not given uses the installation at the current position."
  (interactive)
  (let ((install-rec (rrepo-get-install-rec (rrepo-get-id install-id))))
    (message (concat (format "ID: %s\n" (tabulated-list-get-id))
                     (format "location: %s\n" (car install-rec))
                     (format "Name: %s\n" (cadr install-rec))
                     (format "Category: %s\n" (caddr install-rec))
                     (format "Path: %s\n" (cadddr install-rec))))))

(defun rrepo-uninstall-this (&optional install-id)
  "Uninstall an installation knowing its INSTALL-ID."
  ;; install-id is the relative directory
  (interactive)
  (rrepo-uninstall (rrepo-install->config-name install-id)
              (rrepo-get-id install-id)))

(defun rrepo-install-ids-in-category (&optional category)
  "Return a list of installed repos in CATEGORY.
Defaults to the Emacsn configurations."
  (mapcar 'car (seq-filter
                (lambda (repo) (equal (caddr repo)
                                 (or category 'Emacsn)))
                rrepo-installations)))

(defun rrepo-install-ids ()
  "Return the list of installation names."
  (mapcar #'car rrepo-installations))

(defun rrepo-ag-this-? (&optional install-id)
  "Interactive version of ag-this to prompt for INSTALL-ID."
  (interactive
   (list
    (completing-read "Search-string: " (rrepo-install-ids) nil t)))
  (rrepo-ag-this install-id))

(defun rrepo-ag-this (&optional install-id)
  "Search with Ag on the current installation INSTALL-ID.
Will use INSTALL-ID instead if given."
  (interactive)
  (ag (read-string "Search string: ")
      (rrepo-installation-path (rrepo-get-id install-id))))

(defun rrepo-browse-this ()
  "Browse this installed configuration by discovering its name."
  (interactive)
  (rrepo-browse (rrepo-install->config-name)))

(defun rrepo-update-this-? (&optional install-id)
  "Interactive version of update-this to prompt for INSTALL-ID."
  (interactive
   (list
    (completing-read "Repo to Update: " (rrepo-install-ids) nil t)))
  (rrepo-update-this install-id))

(defun rrepo-update-stable ()
  "Run the update command on the stable Emacs install."
  (interactive)
  (rrepo-update-this-? "stable"))

(defun rrepo-update-dev ()
  "Run the update command on the dev Emacs install."
  (interactive)
  (rrepo-update-this-? "dev"))


(defun rrepo-update-this (&optional install-id)
  "Execute the update command for this configuration with INSTALL-ID."
  (interactive)
  (let* ((install-id  (rrepo-get-id install-id))
         (config (rrepo-install->config install-id))
         (install-path (rrepo-installation-path install-id))
         (default-directory install-path)
         (update-command (alist-get :update-cmd config)))
    (if update-command
        (rrepo-command update-command t t)
      (message "This installation, %s, has no update command." install-id))))

(defun rrepo-dired-this-? (&optional install-id)
  "Interactive version of dired-this to prompt for INSTALL-ID."
  (interactive
   (list
    (completing-read "Dired Repo: " (rrepo-install-ids) nil t)))
  (rrepo-dired-this install-id))

(defun rrepo-dired-this (&optional install-id)
  "Open Dired on the path for the INSTALL-ID identified by the row id."
  (interactive)
  (dired (rrepo-installation-path (rrepo-get-id install-id))))

(defun rrepo-info-this ()
  "Give info for the configuration installed here."
  (interactive)
  (rrepo-info (rrepo-install->config-name)))

(defun rrepo-format-emacs-command-args (path &optional debug)
  "Create Emacs arguments for a configuration installed at PATH.
Using --debug-init if DEBUG is t.

This is assigned in the Emacsn Category as the arguments format
function."
  (interactive)
  (format "--init-directory %s %s"
          (expand-file-name path)
          (if debug
              "--debug-init"
            " ")))

(defun rrepo-make-exec-args (arg-format-fn path &optional debug)
  "Call the ARG-FORMAT-FN create the process command arguments.
takes PATH, and optionally DEBUG."
  (funcall arg-format-fn
           path
           (or debug rrepo-debug-toggle)))

(defun rrepo-run-emacs (&optional install-id)
  "Run Emacs on this INSTALL-ID.
Prompts with known install ids for Emacsn configurations if INSTALL-ID
not given."
  (interactive
   (list
    (completing-read "Choose an installation:"
                     (rrepo-install-ids-in-category) nil t)))
  (rrepo-run-this install-id t))

(defun rrepo-run-this (&optional install-id debug)
  "Run an instance installed at INSTALL-ID / sub-directory.
The install path is set as the \='default-directory\=' for the process.
Using --debug-init if DEBUG is t. Uses the DIRECTORY at the current
position in `rrepo-installed-list' if not given.

Uses the directory name of the repo for it's process name.

The buffer name for the process will be rrepo-<dir> where
<dir> is the directory name.

Note: Setting the \='default-directory\=' for start process has no
affect."
  
  (interactive)
  (let* ((install-id (or install-id (rrepo-get-id install-id)))
         (install-path (rrepo-installation-path install-id))
         (default-directory install-path)
         (category (rrepo-get-installation-category install-id))
         (buffer (format "*rrepo-%s*" install-id))
         (exec-cons (rrepo-get-category-exec category))
         (command (car exec-cons))
         (format-fn (cdr exec-cons))
         (setsid (if (string-equal system-type "gnu/linux")
                     "setsid" ""))
         (args (rrepo-make-exec-args format-fn install-path debug)))
    (message "Run in %s : %s %s %s %s"
             default-directory install-id buffer command args)
    (when command
      ;; Shell expansion is needed for the Emacs executable.
      ;; setsid to fork the process. May need to do something different
      ;; for mac and windows.  detach?
      (start-process-shell-command
       install-id
       buffer
       (format "%s %s %s" setsid command args)))))



;; eshell, term, ansi-term, shell, too variable and personal. This same
;; trick without the '(4) should work for term and ansi-term and vterm.
;; shell needs to have a cd command thrown at it. PIA.
(defun rrepo-eshell-this-? (&optional install-id)
  "Interactive version of eshell-this to prompt for INSTALL-ID."
  (interactive
   (list
    (completing-read "Eshell in Repo: " (rrepo-install-ids) nil t)))
  (rrepo-eshell-this install-id))

(defun rrepo-eshell-this (&optional install-id)
  "Run eshell in the path of the INSTALL-ID or current id.
Requesting a new eshell buffer."
  (interactive)
  (let ((default-directory
          (rrepo-installation-path (rrepo-get-id install-id))))
    (eshell '(4))))

(defun rrepo-set-this-and-install-defaults (&optional install-id)
  "Set the current configuration at install location to the default.
Retrieves the configuration name from the installation INSTALL-ID
of the current insallation or INSTALL-ID if given.

Install new stable and dev installations with this configuration."
  (interactive)
  (rrepo-set-and-install-defaults (rrepo-install->config-name install-id)))

(defun rrepo-vc-status-this-? (&optional install-id)
  "Interactive version of vc-status-this to prompt for INSTALL-ID."
  (interactive
   (list
    (completing-read "Status on Repo: " (rrepo-install-ids) nil t)))
  (rrepo-vc-status-this install-id))

(defun rrepo-vc-status-this (&optional install-id)
  "Open version control status on the repository identified by INSTALL-ID.
\='magit-status\=', \='vc-dir\=' or \='Dired\=' in INSTALL-ID Retrieves
the INSTALL-ID from the current position in the `rrepo-installed-list' if not
given.

The installation directory is opened in various ways in accordance
with the type of version control used.

\='Dired\=' is used if the configuration has no url.
\='magit-status\=' is used if the configuration uses Git.
\='Dired\=' is used if the configuration uses the Url retrieve method.
\='vc-dired\=' is used if the configuration uses any other version
control backend."
  (interactive)
  (let* ((install-id (rrepo-get-id install-id))
         (install-path (rrepo-installation-path install-id))
         (config (rrepo-install->config install-id))
         (url (rrepo-get-attr :url config))
         (vc-backend (rrepo-get-attr :clone-backend config)))

    (if (not url)
        (dired install-path)
      (if (or (not vc-backend)
              (equal vc-backend 'Git))
          (magit-status-setup-buffer install-path)
        (if (equal vc-backend 'Url)
            (dired install-path)
          (vc-dir install-path))))))

(defun rrepo-update-this-category ()
  "Update category for this install."
  (interactive)
  (rrepo-update-category (rrepo-install->config-name)))

(defun rrepo-update-this-type ()
  "Update type for this install."
  (interactive)
  (rrepo-update-type (rrepo-install->config-name)))

(defun rrepo-update-this-status ()
  "Update status for this install."
  (interactive)
  (rrepo-update-status (rrepo-install->config-name)))

(defun rrepo-update-this-description ()
  "Update description for this install."
  (interactive)
  (rrepo-update-description (rrepo-install->config-name)))

(defun rrepo-update-this-note ()
  "Update note for this install."
  (interactive)
  (rrepo-update-note (rrepo-install->config-name)))

(defun rrepo-update-this-clone-backend ()
  "Update clone-backend for this install."
  (interactive)
  (rrepo-update-clone-backend (rrepo-install->config-name)))

(defun rrepo-update-this-clone-args ()
  "Update clone-args for this install."
  (interactive)
  (rrepo-update-clone-args (rrepo-install->config-name)))

(defun rrepo-update-this-install-cmd ()
  "Update install-cmd for this install."
  (interactive)
  (rrepo-update-install-cmd (rrepo-install->config-name)))

(defun rrepo-update-this-update-cmd ()
  "Update update-cmd for this install."
  (interactive)
  (rrepo-update-update-cmd (rrepo-install->config-name)))

(defun rrepo-update-this-url ()
  "Update url for this install."
  (interactive)
  (rrepo-update-url (rrepo-install->config-name)) )


;;--------------------------------------------------------------------
;; Faces
;;--------------------------------------------------------------------

;; (propertize value-string 'face `( :foreground ,color))

(defun rrepo-propertize (field-name fmt value)
  "Format the VALUE with FMT and propertize acording to the FIELD-NAME."
  (propertize
   (format fmt value) 'face (rrepo-get-face field-name value)))

(defun rrepo-get-face (field-name text)
  "Get the desired face for the FIELD-NAME with value of TEXT."
  (cond
   ((eq field-name :name) 'rrepo-name-face)
   ((eq field-name :location) 'rrepo-location-face)
   ((eq field-name :category) 'rrepo-category-face)
   ((eq field-name :description) 'rrepo-description-face)
   ((eq field-name :note) 'rrepo-note-face)
   
   ((eq field-name :type) (rrepo-give-type-face text))
   ((eq field-name :status) (rrepo-give-status-face text))
   ((eq field-name :installed-yn) (rrepo-give-installed-yn-face text))))

(defun rrepo-give-type-face (text)
  "Return the proper face for the value of TEXT in the Type Field."
  (cond ((equal text 'personal) 'rrepo-type-personal-face)
        ((equal text 'distro) 'rrepo-type-distro-face)
        ((equal text 'lib) 'rrepo-type-lib-face)
        ((equal text 'package) 'rrepo-type-package-face)
        ((equal text 'exec) 'rrepo-type-exec-face)
        ((equal text 'elp) 'rrepo-type-elp-face)))

(defun rrepo-give-status-face (text)
  "Return the proper face for the value of TEXT in the Status Field."
  (if (equal text 'works)
      'rrepo-status-works-face
    (if (equal text 'unknown)
        'rrepo-status-unknown-face
      'rrepo-status-rtm-face)))

(defun rrepo-give-installed-yn-face (text)
  "Return the proper face for the value of TEXT in the y/n install Field."
  (if (equal text "Y")
      'rrepo-install-y-face
    'rrepo-install-n-face))

(defface rrepo-name-face
  '((t :inherit font-lock-function-name-face))
  "Face for the name field."
  :group 'rrepo-faces)

(defface rrepo-location-face
  '((t :inherit dired-directory-face))
  "Face for the name field."
  :group 'rrepo-faces)

(defface rrepo-category-face
  '((t :inherit font-lock-string-face))
  "Face for the category field."
  :group 'rrepo-faces)

(defface rrepo-type-distro-face
  '((t :inherit font-lock-comment-face))
  "Face for the type filed with a value of distro."
  :group 'rrepo-faces)

(defface rrepo-type-personal-face
  '((t :inherit font-lock-string-face))
  "Face for the type field with a value of personal."
  :group 'rrepo-faces)

(defface rrepo-type-lib-face
  '((t :inherit bold))
  "Face for the type filed with a value of lib."
  :group 'rrepo-faces)

(defface rrepo-type-package-face
  '((t :inherit bold))
  "Face for the type filed with a value of packages."
  :group 'rrepo-faces)

(defface rrepo-type-exec-face
  '((t :inherit highlight))
  "Face for the type filed with a value of exec."
  :group 'rrepo-faces)

(defface rrepo-type-elp-face
  '((t :inherit font-lock-function-name-face))
  "Face for the type filed with a value of elp."
  :group 'rrepo-faces)

(defface rrepo-status-works-face
  '((t :inherit success))
  "Face for the status field with a value of works."
  :group 'rrepo-faces)

(defface rrepo-status-unknown-face
  '((t :inherit error))
  "Face for the status field with the unknown value."
  :group 'rrepo-faces)

(defface rrepo-status-rtm-face
  '((t :inherit warning))
  "Face for the status field with the RTM value."
  :group 'rrepo-faces)

(defface rrepo-description-face
  '((t :inherit font-lock-doc-face))
  "Face for the description field."
  :group 'rrepo-faces)

(defface rrepo-note-face
  '((t :inherit font-lock-comment-face))
  "Face for the note field."
  :group 'rrepo-faces)

(defface rrepo-install-name-face
  '((t :inherit font-lock-function-name-face))
  "Face for the install-directory field."
  :group 'rrepo-faces)

(defface rrepo-install-y-face
  '((t :inherit success))
  "Face for the install yes-no field."
  :group 'rrepo-faces)

(defface rrepo-install-n-face
  '((t :inherit warning))
  "Face for the install yes-no field."
  :group 'rrepo-faces)

;;--------------------------------------------------------------------
;; Actions
;;--------------------------------------------------------------------

;; ;; Dont switch automatically to the the *rrepo-command* buffer.
;; (add-to-list 'display-buffer-alist
;;              (cons (lambda (bufname _action)
;;                      (string= bufname rrepo-command-buffer-name))
;;                    (cons 'display-buffer-pop-up-window
;;                          '((inhibit-same-window . t)))))

;; for clone and emacs commands.
(defun rrepo-command (command &optional async display)
  "Run a A COMMAND string with ASYNC, or not, at `rrepo-home'.
DISPLAY the `rrepo-command' buffer if true."
  (when (> (length command) 0)
    (message "Executing: %s" command)
    
    (when display
      (get-buffer-create rrepo-command-buffer-name)
      (display-buffer rrepo-command-buffer-name))
    
    ;; (let ((command (format "cd %s; %s" rrepo-home command))))
    (if async
        (async-shell-command  command rrepo-command-buffer-name)
      (progn
        (shell-command  command rrepo-command-buffer-name)))))

(defun rrepo-clone-args (name clone-args &optional destination)
  "Give the CLONE-ARGS as set for NAME and DESTINATION.
Dev and Test installs have a potentially different setting as given
in the variable `rrepo-dev-clone-args', all others will default to the
configuration's setting or empty string."
  (let* ((destination (or destination name))
         (dev (or (equal destination "dev")
                  (equal destination "test")))
         (clone-args (or clone-args nil)))
    
    (if dev
        (or rrepo-dev-clone-args
            clone-args)
      clone-args)))

;;--------------------------------------------------------------------
;;  Running the install-cmd, and possible Emacs on the "test" install.
;;--------------------------------------------------------------------

;; the async shell way. No sentinel, no auto-run.
(defun rrepo-post-install-cmd-shell (install-cmd)
  "Run the post INSTALL-CMD in the current default directory.
Uses \='async-shell-command\='."
  (when (and install-cmd
             (length install-cmd))
    (rrepo-command install-cmd t t)))

(defun rrepo-post-install-cmd-process (install-cmd &optional sentinel-fn)
  "Start a background process for INSTALL-CMD.
Set a SENTINEL-FN function if given so we can run something afterward as
needed. This is how the \='test\=' install is run automatically.

Running the install-cmd this way prevents interaction with the shell
which is required by some install scripts such as the one for Doom
Emacs."
  (when (and install-cmd
             (length install-cmd))
    
    (let ((process (start-process-shell-command
                    "install-cmd"
                    rrepo-command-buffer-name
                    install-cmd)))
      
      (when sentinel-fn
        (set-process-sentinel process sentinel-fn)))))

;; ;; A custom filter to make git clone look nice in the cmd-process.
;; ;; I thought to make the git-clone output look nicer by
;; ;; using a filter on the process. still on the fence about
;; ;; that. Some people say it's a git problem to put ctrl-M
;; ;; everywhere. But the shell-command handles it. Presumably
;; ;; because its a comint buffer and the process buffer is not.
;; ;; I have not yet tested this. The process version of install-cmd
;; ;; is only used when installing the \='test\=' installs so
;; ;; they can be run afterward.
;; ;;
;; ;; Auto-run is pressuring me to add this...
;; (defun ordinary-insertion-filter (proc string)
;;   (when (buffer-live-p (process-buffer proc))
;;     (with-current-buffer (process-buffer proc)
;;       (let* ((last-char (substr string (- (length string) 1)))
;;              (moving (and (= (point) (process-mark proc)))
;;                      (not (eq last-char ))))
;;         (save-excursion
;;           ;; Insert the text, advancing the process marker.
;;           (goto-char (process-mark proc))
;;           (insert string)
;;           (when moving
;;             (set-marker (process-mark proc) (point))))
;;         (if moving (goto-char (process-mark proc)))))))

(defun rrepo-make-post-install-cmd-sentinel (install-id)
  "Create a lambda function for the post install using INSTALL-ID."
  (when (equal install-id "test")
    (lambda (process event)
      (if (equal event "finished\n")
          (rrepo-run-this "test" t)
        (message "Process: %s had the event '%s'" process event)))))

(defun rrepo-run-install-cmd (install-cmd path)
  "Run the post clone INSTALL-CMD at PATH.
  
\='rrepo-post-install-cmd-process\=' is a process as opposed to a shell.
This allows for a sentinal which can then run another
process. Which we want for the \='test\=' installation
which we run directly after installing.
We wait for the async process to finish by using a sentinel
and then run Emacs on the test installation.

The async process does not allow for interaction with
the process, where as the \='rrepo-post-install-cmd-shell\=' does. So
unless we need the sentinal, we just run the \='shell-command\='.

This is of utmost importance for the Doom install as it actually asks a
question which needs answering. This does also mean that using the full
testing facility of rrepo with Doom does not work properly. The Doom
install script would be waiting for input forever."
  
  (let* ((default-directory path)
         (install-id (rrepo-path-end path))
         (name (rrepo-install->config-name install-id))
         (auto-run (not (equal name 'Doom))))
    
    (when (not auto-run)
      (message "Rrepo: Auto-run functionality is not available for Doom."))
    
    (if (and auto-run
             (or (equal install-id "test")
                 rrepo-auto-run))
        
        (rrepo-post-install-cmd-process install-cmd
                                   (rrepo-make-post-install-cmd-sentinel
                                    install-id))
      (rrepo-post-install-cmd-shell install-cmd))))

;;-------------------------------------------------------------
;; Initializing a repository that does not yet have a remote.
;;-------------------------------------------------------------

(defun rrepo-init-new-repo (&optional name destination)
  "Create a new repository for configuration in Rrepo home.
Its NAME will be used by default.
This is currently only available for Git. It is easily
extendable to other repository types if someone knows what
is needed by them.

It does all the initial steps towards creating a new repostory except
the push. It creates a README.org from a format template which is set in
the variable `rrepo-readme-template' or if a file is set in
`rrepo-readme-template-file' it will use that that instead. The template
should be a format string with places for name and description.

It will be installed by using it's
clone-backend. If not given, the Name will be retrieved with
\"tabulated-list-get-id\". If DESTINATION is given it will be placed
there. If no DESTINATION is given, it will be prompted for with the NAME
as the default value.

If NAME is not given, the current configuration will be used.
If DESTINATION is not given, the configuration NAME will be used.

The destination will be prompted for using the entry name. If an empty
string is given, the actual base name of the url will be used.

The installation name has no bearing on the README.org file or the
remote repository. The base name name from the url is used where it is
needed.

Adds the DESTINATION and NAME entry to the rrepo-installations list.
So that this is a workable repository even without an existing remote.
It will have it's first commit and will be ready to push when the remote
exists.

At the end of the process there will be an option to browse to your
version control provider to create the remote repository."
  (interactive)
  (let* ((name (rrepo-get-id name))
         (config (rrepo-get-config name))
         (url (alist-get :url config))
         (clone-backend (alist-get :clone-backend config))
         (repo-name (if url (file-name-base url)
                      name))
         (description (alist-get :description config))
         (category (rrepo-get-attr :category config))
         (destination
          (or destination
              (read-no-blanks-input
               "Installation directory: "
               (format "%s" name))))
         ;; get name from the url if we didn't get one.
         (destination (or destination
                          (if (> (length destination) 0)
                              destination
                            repo-name)))
         (install-path (rrepo-make-install-path category destination)))

    (make-directory install-path)
    (rrepo-add-install name install-path)
    (rrepo-write-readme-template (file-name-base url) description install-path)
    (rrepo-init-repo-command clone-backend url install-path)
    (message (concat
              (format "Rrepo: Repository %s is ready to go " name)
              (format "with Remote set to %s\n" url)
              "Push it once you have created it."))
    (funcall rrepo-post-new-init-fn url)))

(defun rrepo-browse-to-account-of-url (url)
  "Ask to open browser on URL, browse if yes.
If the url is a Git url, convert it to https.
URL is expected to be the URL of a repostory.
Chop off the name to arrive at the user account on the host."
  (let ((url-to-browse (rrepo-fix-git-url-to-browse url)))
    (when (yes-or-no-p
           "Would you like to open a browser to create your remote repository ? ")
      (message "Rrepo: Opening a browser to: %s"
               (file-name-directory url-to-browse))
      (browse-url (file-name-directory url-to-browse)))))

(defun rrepo-fix-git-url-to-browse (url)
  "Fix URL is in the alternative git@server:person/repo format.
Create a browseable URL from a git URI."
  (if (string-match "^git@" url)
      (string-replace "git@" "https://"
                      (string-replace ":" "/" url))
    url))

(defun rrepo-get-readme-text (name description)
  "Get a reade me template and fill in the NAME and DESCRIPTION.
Look for file in the variable `rrepo-readme-template-file' if not
found use the value held in `rrepo-readme-template'.

The template is a format string and should have a place for
name and description."
  (if (and rrepo-readme-template-file
           (f-file? rrepo-readme-template-file))
      (with-current-buffer (get-buffer-create rrepo-work-buffer)
        (insert-file-contents rrepo-readme-template-file)
        (format (buffer-string) name description))
    (format rrepo-readme-template name description)))

(defun rrepo-write-readme-template (name description path)
  "Write a README.org file at PATH using a format template.
Fills in NAME and DESCRIPTION as fields in the template."
  (let ((readme-file (file-name-concat path "README.org")))
    (with-temp-file readme-file
      (insert (rrepo-get-readme-text name description)))))

(defun rrepo-init-repo-command (clone-backend url path)
  "Create and execute an Initialize command for CLONE-BACKEND using URL.
PATH is set as the `default-directory' for the shell command to execute
within."
  (let ((default-directory path)
        (command
         (if (not clone-backend)
             (alist-get 'Git rrepo-init-repo-commands)
           (alist-get clone-backend rrepo-init-repo-commands))))

    (if command
        (rrepo-command (format command url) t t)
      (message
       (format "Rrepo: Initialize repository command is not defined for %s."
               clone-backend)))))

;;--------------------------------------------------------------------
;;  Installing / cloning.
;;--------------------------------------------------------------------

(defun rrepo-install (&optional name destination)
  "Install configuration to Rrepo home.
Its NAME will be used by default. It will be installed by using it's
clone-backend. If not given, the Name will be retrieved with
\"tabulated-list-get-id\". If DESTINATION is given it will be placed
there. If no DESTINATION is given, it will be prompted for with the NAME
as the default value.

If NAME is not given, the current configuration will be used.
If DESTINATION is not given, the configuration NAME will be used.

If the CLONE-BACKEND is Git, magit-clone is used, otherwise vc-clone
will be used. In the case of magit-clone, the insertion into the
rrepo-installations list and the INSTALL-CMD for the configuration will be
run as a post-clone hook. No such mechanism is available for vc-clone.

The destination will be prompted for using the entry name. If an empty
string is given, the actual base name of the url will be used.

Adds the DESTINATION and NAME entry to the rrepo-installations list."

  
  (interactive)

  ;; FIXME. - refactor this ugliness.
  
  (let* ((.name (rrepo-get-id name))
         (.config (rrepo-get-config .name))
         (.url (alist-get :url .config))
         (.repo-name (if .url (file-name-base .url)
                       .name))
         (.category (rrepo-get-attr :category .config))
         (.destination
          (or destination
              (read-no-blanks-input
               "Installation directory: "
               (format "%s" .name))))
         ;; get name from the url if we didn't get one.
         (.destination (or .destination
                           (if (> (length .destination) 0)
                               .destination
                             .repo-name)))
         (.install-path (rrepo-make-install-path .category .destination)))
    
    (let-alist .config
      ;; if no url create the directory.
      ;; Accomodates an empty gnu install.
      ;; Run it with debug if the install dir is 'test'.
      (if (not .:url)
          (when (not (f-directory? ..install-path))
            (make-directory ..install-path t)
            (rrepo-add-install ..name ..install-path)
            (when (equal "test" ..destination)
              (rrepo-run-this ..destination t)))

        (if (equal 'Url .:clone-backend)
            (rrepo-install-with-url
             .:url .:name
             ..install-path .:install-cmd)
          
          (if (or (not .:clone-backend)
                  (equal 'Git .:clone-backend))
              
              (progn
                (add-hook 'magit-post-clone-hook #'rrepo-post-install)
                (magit-clone-regular .:url
                                     ..install-path
                                     (rrepo-clone-args .:name
                                                  .:git-clone-args
                                                  ..install-path)))
            (rrepo-install-with-vc .:name
                              .:url
                              (or .:clone-backend 'Git)
                              ..install-path
                              .:install-cmd)))))))


;;--------------------------------------------------------------------
;;  The actual magit, vc and with-url clone/install functions
;;--------------------------------------------------------------------

(defun rrepo-post-install ()
  "Function to use as a `magit-post-clone-hook'.

Magit sets the \='default-directory\=' to the clone directory
before running its hooks.

Retrieves the remote url with magit, and then finds the configuration
with that url.

Uses the current default directory to determine the install
directory name to update the `rrepo-installations' list.

If there is an install-cmd it will be run in the current
\='default-directory\=' which Magit sets before running the post
clone hooks."

  (let* ((url (magit-get "remote" "origin" "url"))
         (config (rrepo-get-config-from-url url))
         (name (alist-get :name config))
         (install-cmd (alist-get :install-cmd config))
         ;; emacs doesn't like the trailing / on the --init-directory.
         (path (string-remove-suffix "/" default-directory)))

    ;; only do something if we've caught our own clone.
    (when config
      (remove-hook 'magit-post-clone-hook #'rrepo-post-install)
      (rrepo-add-install name path)
      (rrepo-run-install-cmd install-cmd path))))

(defun rrepo-install-with-vc (name url backend install-path install-cmd)
  "Clone repo NAME at URL with BACKEND at INSTALL-PATH.
If the target directory exists after cloning, then
add the installation entry to `rrepo-installations' and
run the INSTALL-CMD if there is one."
  
  (vc-clone url
            (intern backend)
            install-path)
  
  ;; The install directory exists, add it to the installations.
  ;; and run its install command if it has one.
  (when (f-directory? install-path)
    (rrepo-add-install name install-path)
    (rrepo-run-install-cmd install-cmd install-path)))

(defun rrepo-install-with-url (url name install-path install-cmd)
  "Retrieve a url synchronously from URL.
Save in it's filename under INSTALL-PATH.
Add an install entry For NAME, with INSTALL-PATH.
Run the INSTALL-CMD in the resulting path after
the file has been saved."
  
  (let ((this-buffer (current-buffer)))
    (set-buffer (get-buffer-create rrepo-download-buffer-name))
    
    (with-current-buffer (url-retrieve-synchronously url)
      (let* ((obj (url-generic-parse-url url))
             (path (directory-file-name
                    (car (url-path-and-query obj))))
             (file-path (file-name-concat
                         install-path
                         (file-name-nondirectory path))))
        
        (if (not (f-directory? install-path))
            (make-directory install-path))
        (goto-char (point-min))
        (search-forward "\n\n")
        (write-region (point) (point-max) file-path)
        ;; (current-buffer)

        (message "Saved %s" file-path)))

    (set-buffer this-buffer)
    ;; Add install record.
    (rrepo-add-install name install-path)
    (rrepo-run-install-cmd install-cmd install-path)))

;;--------------------------------------------------------------------
;; uninstalling, removing, deleting.
;;--------------------------------------------------------------------

(defun rrepo-uninstall (&optional name install-id)
  "Un-install the given configuration of NAME at INSTALL-ID.
If NAME and INSTALL-ID are not given, the NAME of the current
configuration will be used.

If INSTALL-ID is not given, installations will be searched,
giving a choice of installation directories if more than
one exists."
  (interactive)

  (let* ((name (rrepo-get-id name))
         (install-id (rrepo-get-install-location name install-id))
         (path (rrepo-installation-path install-id)))

    (when install-id
      (when (yes-or-no-p
             (format "Really uninstall %s from %s ?" name path))
        
        (rrepo--delete-install path)
        (rrepo-rm-install name install-id)))))

(defun rrepo--delete-install (path)
  "Uninstall the configuration installed in PATH.
Remove the install directory with its fully qualified name."
  (when (and path
             (f-directory? path))
    (delete-directory path t)))

(defun rrepo-re-install (&optional name)
  "Un-install and Re-install an installed configuration with NAME.
Uses the current configuration if NAME is not given."
  (interactive)
  (let ((name (rrepo-get-id name)))
    (rrepo-uninstall name)
    (rrepo-install name)))

(defun rrepo-uninstall-all (&optional name)
  "Uninstall any installations of configuration with NAME.
If name is not given uses the configuration at the current pos."
  (let* ((name (rrepo-get-id name))
         (installs (rrepo-get-installations name)))
    (when (> (length installs) 0)
      (when (yes-or-no-p
             (format
              "Really delete all installations of %s ? "
              name))
        
        (mapcar (lambda (x)
                  (rrepo--delete-install (cadddr x) )
                  (rrepo-rm-install (cadr x) (car x)))
                installs)))))

(defun rrepo-remove (&optional name)
  "Remove current id or NAME from `rrepo-configurations'.
Uninstall all installations of NAME.
If name is not given uses the configuration at current position."
  (interactive)
  
  (let ((name (rrepo-get-id name)))
    (when (yes-or-no-p
           (format
            "Really remove %s from Rrepo ? "
            name))
      (rrepo-uninstall-all name)
      (setq rrepo-configurations
            (assoc-delete-all name rrepo-configurations))))
  (rrepo-refresh-and-save))

;;--------------------------------------------------------------------
;; Actions on repos and their configurations.
;;--------------------------------------------------------------------

(defun rrepo-browse (&optional name)
  "Browse the url for the configuration with NAME.
If NAME is not given, uses the configuration at current position."
  (interactive)
  (let-alist (rrepo-get-config (rrepo-get-id name))
    (if .:url
        (browse-url .:url)
      (message "There is no URL for %s."
               (rrepo-get-id name)))))

(defun rrepo-dired (&optional name install-id)
  "Open Dired on the configuration's install PATH.
Optionally takes NAME or INSTALL-ID, the installation key.
to installation entry INSTALL-ID."
  (interactive)
  (dired (rrepo-get-path-for-id name install-id)))

(defun rrepo-eshell (&optional name install-id)
  "Open eshell on the configuration's install path.
Optionally takes NAME or INSTALL-ID, the installation key."
  (interactive)
  (rrepo-eshell-this (rrepo-get-install-key-for-id name install-id) ))

(defun rrepo-ag (&optional name install-id)
  "Search an installation with Ag, the Silver Searcher.
Optionally takes NAME or INSTALL-ID, the installation key.
to find the path from the installation entry.

The default is to use ID/NAME of the current row to find
a potential installation target."
  (interactive)
  (rrepo-ag-this (rrepo-get-install-key-for-id name install-id)))

(defun rrepo-info (&optional name)
  "Show all information known about the config identified by NAME.
If name is not given uses the configuration at the current position."
  (interactive)
  (let-alist (rrepo-get-config (rrepo-get-id name))
    (message (concat (format "ID: %s\n" (tabulated-list-get-id))
                     (format "Name: %s\n" .:name)
                     (format "Category: %s\n" .:category)
                     (format "Description: %s\n" .:description)
                     (format "Repo: %s\n" .:url)
                     (format "Note: %s\n" .:note)
                     (format "Type: %s\n" .:type)
                     (format "Status: %s\n" .:status)
                     (format "Clone backend: %s\n"
                             (or .:clone-backend 'Git))
                     (format "Git Clone-args: %s\n"
                             (or .:git-clone-args " "))
                     (format "Install-cmd: %s\n"
                             (or .:install-cmd " "))
                     (format "Update-cmd: %s\n"
                             (or .:update-cmd " "))
                     (format "Installations: %s"
                             (or (rrepo-get-installation-dirs .:name)
                                 "None"))))))

(defun rrepo-run (&optional name install-id debug)
  "Run the categorie's executable on repo of NAME with INSTALL-ID.
Uses repo at current position if NAME is not given.
Provides the DEBUG option for use as desired."
  (interactive)
  (let* ((install-id (rrepo-get-install-key-for-id name install-id)))

    (if install-id
        (rrepo-run-this install-id debug)
      (message "No directory to run in."))))

(defun rrepo-run-installed ()
  "Run one of the installed configurations.
Prompts for the installation from a selection list
of installs."
  (interactive)
  (let ((install-id
         (rrepo-choose-installation)))
    (when install-id
      (rrepo-run-this install-id))) )

(defun rrepo-vc-status (&optional name install-id)
  "Open \='magit-status\=', \='vc-dir\=' or \='Dired\=' on install.
Uses NAME and INSTALL-ID if given.
Uses the NAME at current position otherwise."
  (interactive)
  (let ((install-id (rrepo-get-install-key-for-id name install-id)))
    
    (if install-id
        (rrepo-vc-status-this install-id)
      (message "No Installation for %s." install-id))))

;;--------------------------------------------------------------------
;; Manipulate configuration entries and add new ones.
;;--------------------------------------------------------------------

(defun rrepo-add-install (name install-path)
  "Add the INSTALL-PATH and NAME and category to the `rrepo-installations' alist.
Uses NAME if DIR is not given. The value is a list of the Name, category
and the full installation path."
  (let* ((category (rrepo-get-config-category name))
         (dir (rrepo-path-end install-path)))
    (setq rrepo-installations
          (map-insert rrepo-installations
                      (format "%s" (or dir name))
                      (list name category install-path))))
  (rrepo-refresh-and-save))

(defun rrepo-rm-install (name &optional install-id)
  "Remove the install INSTALL-ID and NAME from `rrepo-installations' alist."
  (let ((install-id (or install-id (format "%s" name))))
    (setq rrepo-installations (assoc-delete-all install-id rrepo-installations)))
  (rrepo-refresh-and-save))

;;--------------------------------------------------------------------
;; Interactively adding a new repo configuration
;;--------------------------------------------------------------------

(defun rrepo-move-to-name (name &optional next)
  "Move point to row with entry for NAME.
if NEXT is true move forward one line, otherwise
go to point min."
  (if next
      (forward-line)
    (point-min))
  (if (equal (tabulated-list-get-id) name)
      nil
    (rrepo-move-to-name name t)))

(defun rrepo-add-new ()
  "Interactively add a new configuration.
This does not prompt for clone-args as it is an unusual need.
Use the `rrepo-update-clone-args' function as needed."
  (interactive)
  (let* ((name (intern (read-no-blanks-input "Configuration Name: ")))
         (config
          (list (cons :name name)
                (rrepo-read-str->cons :url "URL: ")
                (rrepo-read-selection->cons :category
                 "Select the Category: "
                 (rrepo-get-category-names))
                (rrepo-read-selection->cons :type
                 "Select the Type: "
                 rrepo-type-values)
                (rrepo-read-selection->cons :status
                 "Select the Status: "
                 rrepo-status-values)
                (rrepo-read-selection->cons :clone-backend
                 "Select the Clone backend: "
                 rrepo-clone-backends)
                (rrepo-read-str->cons :install-cmd
                 "Installation comand to execute after clone: ")
                (rrepo-read-str->cons :update-cmd
                 "Update comand to execut for updates: ")
                (rrepo-read-str->cons :description "Description: ")
                (rrepo-read-str->cons :note "Note: "))))
    (setq rrepo-configurations (rrepo-insert-config config))
    (rrepo-refresh-and-save)
    ;; Go find it in the re-rendered list.
    (when (string-match "rrepo-" (buffer-name (current-buffer)))
      (rrepo-move-to-name name))))

;;--------------------------------------------------------------------
;; Getting inputs to update a repo configuration entry.
;;--------------------------------------------------------------------

(defun rrepo-read-str->cons (key prompt &optional value)
  "Prompt for input using PROMPT and value, create a cons with KEY."
  (cons key (string-trim (read-string prompt value))))

(defun rrepo-read-selection->cons (key prompt selections)
  "Prompt for input using PROMPT and SELECTIONS, create a cons with KEY."
  (cons key (intern (completing-read prompt selections nil t))))

(defun rrepo-update-cons (name key prompt &optional selections value)
  "Update a cons for NAME and KEY using PROMPT, SELECTIONS and VALUE.
Prompt as appropriate for strings or a select list creating a cons and
updating the repo configuration of NAME with the new value."
  (if selections
      (rrepo-update-config name key
                      (completing-read prompt selections nil t))
    (rrepo-update-config name key
                    (string-trim (read-string prompt value))))
  (rrepo-refresh-and-save))

;; Status and Type are Select lists.
(defun rrepo-update-status (&optional name)
  "Update the Status for the repo configuration of NAME.
Uses configuration at current position if NAME not given."
  (interactive)
  (rrepo-update-cons (rrepo-get-id name)
                :status
                "Status of Configuration ?:"
                rrepo-status-values))

(defun rrepo-update-type (&optional name)
  "Update the type for the repo configuration of NAME.
Uses configuration at current position if NAME is not given."
  (interactive)
  (rrepo-update-cons (rrepo-get-id name)
                :type
                "Type of Configuration ?: "
                rrepo-type-values))

(defun rrepo-update-category (&optional name)
  "Update the category for the repo of NAME.
Uses configuration at current position if NAME is not given."
  (interactive)
  (rrepo-update-cons (rrepo-get-id name)
                :category
                "Category of Repo ?: "
                (rrepo-get-category-names)))

(defun rrepo-update-clone-backend (&optional name)
  "Update the vc-clone-backend for repo configuration of NAME.
Uses configuration at current position if NAME is not given."
  (interactive)
  (rrepo-update-cons (rrepo-get-id name)
                :clone-backend
                "Clone Backend: "
                rrepo-clone-backends))

;; The rest are strings
(defun rrepo-update-clone-args (&optional name)
  "Update the git-clone-args used with magit for repo configuration of NAME.
The most likely value would be a branch such as
--branch my-dev-branch.
Uses configuration at current position if NAME is not given."
  (interactive)
  (rrepo-update-cons (rrepo-get-id name)
                :git-clone-args
                "Clone Args for Magit: "))

(defun rrepo-update-url (&optional name)
  "Update the url for the repo configuration of NAME.
Uses configuration at current position if NAME is not given."
  (interactive)
  (let* ((name (rrepo-get-id name))
         (config (rrepo-get-config name))
         (url (rrepo-get-attr :url config)))
    (rrepo-update-cons name
                  :url
                  "Repo URL: "
                  nil
                  url)))

(defun rrepo-update-description (&optional name)
  "Update the description for the repo configuration of NAME.
Uses configuration at current position if NAME is not given."
  (interactive)
  (rrepo-update-cons (rrepo-get-id name)
                :description
                "Description: "))

(defun rrepo-update-note (&optional name)
  "Update the the note for the repo configuration with NAME."
  (interactive)
  (rrepo-update-cons (rrepo-get-id name)
                :note
                "Note: "))

(defun rrepo-update-install-cmd (&optional name)
  "Update the the install-cmd for the repo configuration with NAME.
The install-cmd will be run after cloning inside the destination
directory of the clone.
Uses configuration at current position if NAME is not given."
  (interactive)
  (rrepo-update-cons (rrepo-get-id name)
                :install-cmd
                "Install command to run after cloning: "))

(defun rrepo-update-update-cmd (&optional name)
  "Update the the update-cmd for the repo configuration with NAME.
The install-cmd will be run after cloning inside the destination
directory of the clone.
Uses configuration at current position if NAME is not given."
  (interactive)
  (rrepo-update-cons (rrepo-get-id name)
                :update-cmd
                "Update command to run to get updates: "))

(defun rrepo-update-config (name key value)
  "Create a new repo configuration from NAME with the KEY and VALUE given.
Copy the named configuration, and replace or add the key value entry.
Remove the named configuration from the `rrepo-configurations' and add the new
one back in."
  (let* ((config (rrepo-get-config name))
         (config (assoc-delete-all key
                                   config))
         (configurations (assoc-delete-all name rrepo-configurations)))
    (setq rrepo-configurations
          (map-insert configurations
                      name
                      (map-insert config key value))))
  (rrepo-refresh-and-save))

;;--------------------------------------------------------------------
;; The default stable, dev and test installs
;;--------------------------------------------------------------------

(defun rrepo-set-default (&optional name)
  "Set the Emacsn configuration NAME for the default Emacs configuration.

This will be the configuration used to create \='stable\=' and
\='dev\=' installs. If name is not given, ask
for the name from the tabulated-list in the mode.
Uses the repo at current position if name not given."
  (interactive)
  (let* ((name (rrepo-get-id name))
         (category (rrepo-get-attr-from-named name :category)))

    (if (equal category 'Emacsn)
        (progn
          (setq rrepo-default-emacs-configuration name)
          (message "Set the Default Emacsn configuration to %s"
                   rrepo-default-emacs-configuration)
          (rrepo-save-data))
      (message "Setting Defaults is only valid for Emacs configuration repos."))))

(defun rrepo-set-and-install-defaults (&optional name)
  "Set and install the default Emacs configuration with NAME.
Installs the stable and dev Emacs installs.
Uses the repo at the current position if NAME is not given."
  (interactive)
  (let* ((name (rrepo-get-id name))
         (category (rrepo-get-attr-from-named name :category)))

    (if (equal category 'Emacsn)
        (when (yes-or-no-p
               (format
                "Do you really want to create fresh stable,
dev installations using %s ?" name))

          (rrepo-set-default name)
          (rrepo-replace-defaults))
      (message "Setting Defaults is only valid for Emacs configuration repos."))))

(defun rrepo-install-defaults ()
  "Create the default configuration stable and dev installations.
Removes previously installed configurations of stable, dev and
test if they exist. Does not install a new test as that will
happen when a fresh test is run."
  (interactive)

  (rrepo-uninstall-defaults)

  (rrepo-install rrepo-default-emacs-configuration "stable")
  (rrepo-install rrepo-default-emacs-configuration "dev"))

(defun rrepo-uninstall-defaults ()
  "Remove the default stable and dev configurations."
  (rrepo-uninstall-a-default rrepo-default-emacs-configuration "stable")
  (rrepo-uninstall-a-default rrepo-default-emacs-configuration "dev")
  (rrepo-uninstall-a-default rrepo-default-emacs-configuration "test"))

(defun rrepo-uninstall-a-default (name install-id)
  "Uninstall the default stable, dev or test configuration of NAME at INSTALL-ID.
This just does the deed and doesn't ask for confirmation."
  (rrepo--delete-install (rrepo-installation-path install-id))
  (rrepo-rm-install name install-id))

(defun rrepo-replace-defaults (&optional name)
  "Replace stable & dev installations with the configuration of NAME.
setting it as the default, for use as test.
If NAME is not given, the current configuration will become the new
default."
  (interactive)
  (rrepo-uninstall-defaults)
  (when name
    (rrepo-set-default name))
  (rrepo-install-defaults))

(defun rrepo-run-fresh-test ()
  "Uninstall, clone, and run the \='test\=' installation.
Uses the default configuration for all operations
Then runs the fresh install with --debug-init.
The intention is to test a fresh install of the configuration as
it is in the repository before committing to an update of the
\='stable\=' configuration.

The test dir always runs after a clone it is automatically added to
the post-clone install command."
  (interactive)
  (message "Emacsn: doing a fresh install and run of 'test'.")
  (rrepo-uninstall-a-default rrepo-default-emacs-configuration "test")
  (rrepo-install rrepo-default-emacs-configuration "test"))

(defun rrepo-toggle-debug ()
  "Toggle the value of debug.
Allows adding debug options in the process format function for any
processes run on an repository loctation. Example: Allows any run to
have the --debug-init flag added to the Emacs command."
  (interactive)
  (setq rrepo-debug-toggle (not rrepo-debug-toggle))
  (when rrepo-debug-toggle
    (message "Rrepo: debug is on.")))

(defun rrepo-toggle-auto-run ()
  "Toggle the value of auto-run.
When set to true, Rrepo will automatically run the category exec command
for the repository after the clone and the install-cmd have finished."
  (interactive)
  (setq rrepo-auto-run (not rrepo-auto-run))
  (when rrepo-auto-run
    (message "Rrepo: Auto run is on.")) )

;;--------------------------------------------------------------------
;;  Categories of repositories.
;;--------------------------------------------------------------------

(defun rrepo-add-to-categories (category-list)
  "Given a CATEGORY-LIST add them to the list of current categories.
This is the recommended way to add new categories in your configuration."
  (setq rrepo-categories (append rrepo-categories category-list)))

(defun rrepo-get-named-category (name)
  "Get category with NAME from the categories list."
  (rrepo-get-category :name name))

(defun rrepo-get-category (key value)
  "Get the first config with KEY and VALUE from the categories list."
  (car (rrepo-find-categories key value)))

(defun rrepo-get-category-exec (cat-name)
  "Find the exec command for the category with CAT-NAME.
Return a cons of the execution name and the argument format function."
  (let* ((category (car (rrepo-find-categories :name cat-name)))
         (exec-cmd (alist-get :exec-command category)))
    (when exec-cmd
      (cons exec-cmd (alist-get :exec-format-args-fn category)))))

(defun rrepo-get-category-directory (cat-name)
  "Given CAT-NAME, retrieve the installation directory used."
  (alist-get :dir (rrepo-get-category :name cat-name)))

(defun rrepo-get-category-names ()
  "Return a list of the category symbol names."
  (mapcar (lambda (cat) (alist-get :name cat)) rrepo-categories))

(defun rrepo-filter-category (key value category)
  "Filter a CONFIG, if KEY VALUE is in CATEGORY return it."
  (if (equal value (alist-get key category))
      category
    nil))

(defun rrepo-find-categories (key value)
  "Find all matching category entries in `rrepo-categories'.
Searching to match each which has this KEY with VALUE."
  (remq nil
        (mapcar
         (lambda (c)
           (rrepo-filter-category key value c))
         rrepo-categories)))

;;--------------------------------------------------------------------
;; The Rrepo categories Buffer and category-mode
;;--------------------------------------------------------------------

(defvar-keymap rrepo-category-mode-map
  :doc "Local keymap for rrepo category mode buffers."
  :parent tabulated-list-mode-map
  "RET" #'rrepo-cat-select
  "C" #'rrepo-cat-clear
  "V" #'rrepo-installed-list
  "v" #'rrepo-list
  "e" #'rrepo-emacsn-list)

(define-derived-mode rrepo-category-mode
  tabulated-list-mode
  "rrepo-categories"
  "Major mode listing of the repo categories.

Provides an easy to read category listing as a chooser."
  (setq-local tabulated-list-format
              ;;(name width sort . props)
              [("name" 14 t)
               ("directory" 20 t)
               ("description" 45 nil)])
  
  (setq-local tabulated-list-entries #'rrepo-format-category-entries)
  (setq tabulated-list-padding 2
        tabulated-list-sort-key (cons "name" nil))
  (tabulated-list-init-header))

(defun rrepo-format-category-entries ()
  "Return a list of ids and fields in the tabulated list format."
  ;; (name (name location description))
  (sort
   (mapcar #'rrepo-category-to-row
           rrepo-categories)))

(defun rrepo-category-to-row (category)
  "Reshape the category given in CATEGORY into a formatted row.
First comes the ID, then the list of field data strings."
  (let-alist category
    (list .:name
          (vector
           (rrepo-propertize :name "%-14s" .:name)
           (rrepo-propertize :location "%-20s" (or .:dir .:name))
           (rrepo-propertize :description "%-45s"
            (if (> (length .:description) 0)
                .:description
              "No Description"))))))

(defun rrepo-category-list ()
  "Show a tabulated mode buffer listing the repo categories."
  (interactive)
  (switch-to-buffer (get-buffer-create rrepo-categories-buffer-name))
  (rrepo-category-mode)
  (tabulated-list-print))

;; Category actions

(defun rrepo-cat-select ()
  "Set the category filter to the selected category and exit."
  (interactive)
  (setq rrepo-category-filter (rrepo-get-id))
  (kill-buffer)
  (rrepo-list))

(defun rrepo-cat-clear ()
  "Set the category-filter to nil and exit.
This is causes all listings to show all categories of installations and
repos."
  (interactive)
  (setq rrepo-category-filter nil)
  (kill-buffer)
  (rrepo-list))

;;----------------------------------------------------------------------
;; Package actions for ELP type repos.
;;----------------------------------------------------------------------


(defun rrepo-diviner-fetcher (url)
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

(defun rrepo-non-forge-fetchers ()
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

(defun rrepo-format-recipe (name  url)
  "Format a package-build recipe.
Uses the NAME and URL to format a recipe."
  (let ((fetcher (rrepo-diviner-fetcher url)))
    (concat
     (format "(%s\n" name)
     (format " :fetcher %s\n" fetcher)
     (if (memq fetcher package-recipe--forge-fetchers)
         (format " :repo \"%s\")\n" (rrepo-format-user-repo url))
       (format " :url \"%s\")\n" url)))))

(defun rrepo-create-recipe-for-this (&optional install-id)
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
         (recipe (rrepo-format-recipe name url)))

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

(defun rrepo-byte-compile-checkdoc (file)
  "Byte-compile and checkdoc a FILE."
  (byte-compile-file file)
  (checkdoc-file file))

(defun rrepo-compile-checkdoc-this (&optional install-id)
  "Byte compile and checkdoc all Emacs Lisp files in the repository.
Uses INSTALL-ID if given. Operates within the current Emacs session."
  (interactive)
  (let* ((install-id (rrepo-get-id install-id))
         (install-path (rrepo-installation-path install-id)))
    (message
     "Rrepo: Compiling and checking doc on .el files for repo: %s at path: %s."
     install-id install-path)
    (mapc #'rrepo-byte-compile-checkdoc (rrepo-get-el-files-in-repo install-path))) )

(defun rrepo-real-file-name-base (path)
  "Return the filename base of PATH even if it ends with /."
  (file-name-base
   (if (equal "/"
              (substring path (1-(length path)) (length path) ))
       (substring path 0 (1- (length path)))
     path)))

(defun rrepo-readme->pkg-texi-here ()
  "Convert Readme.org to texi in the current buffer's directory.
It is only necessary to be in the working default directory where the
README.org file can be found. The result will be a .texi file named
after the base-name in the url from the repository's configuration."
  (interactive)
  (rrepo-readme->pkg-texi-this
   (rrepo-real-file-name-base default-directory)))

(defun rrepo-readme->pkg-texi-this (&optional install-id)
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

(defun rrepo-get-package-requirements (el-file)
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

(defun rrepo-get-el-files-in-repo (repo-path)
  "Return a list of expanded Emacs Lisp file names in repository.
The repository should be located at the path indicated by REPO-PATH."
  (mapcar #'expand-file-name
          (directory-files-recursively repo-path "\.el$")))

(defun rrepo-get-package-requirements-for-repo (repo-path)
  "Get the packages required by the Emacs Lisp files in repository.
Searches REPO-PATH for all .el files in the repostiory for required packages
and returns unique list."
  (seq-filter (lambda (pkg)  (not (equal (car pkg) 'emacs)))
              (delete-dups (car (mapcar #'rrepo-get-package-requirements
                                        (rrepo-get-el-files-in-repo repo-path))))))

(defun rrepo-list-package-names (package-list)
  "Turn the PACKAGE-LIST into a string of names."
  (mapconcat (lambda (pkg)
               (format "%s" (car pkg)))
             package-list " "))

(defun rrepo-make-pkg-init (package-list)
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
   (rrepo-list-package-names package-list)
   "))\n\n"
   "(package-install-selected-packages t)\n"))

(defun rrepo-batch-compile-path ()
  "Runtime concatenation of `rrepo-home' and the `rrepo-test-directory'."
  (expand-file-name rrepo-test-directory rrepo-home))

(defun rrepo-make-test-init-el (package-list)
  "Create an init.el file which will load the given packages.
Intended to be used for byte compiling an Emacs Lisp package
in a clean environment. PACKAGE-LIST should be a list of cons
like the package list found in the Requirements: section of
a package header."

  (let ((full-path (rrepo-batch-compile-path)))
    (when  (f-directory? full-path)
      (delete-directory full-path t))

    (make-directory full-path t)

    (when package-list
      (with-temp-file
          (file-name-concat full-path "init.el")
        (insert
         (rrepo-make-pkg-init package-list))))))

(defun rrepo-batch-compile-this (&optional install-id)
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
           (rrepo-batch-compile-path) "init.el")))

    (rrepo-make-test-init-el
     (rrepo-get-package-requirements-for-repo install-path))

    ;; Run the batch command asynchronously with the temporary test
    ;; directory, to compile all Emacs Lisp files in the repository.
    (rrepo-command
     (format rrepo-batch-test-command-format
             (rrepo-batch-compile-path)
             init-file-path
             (mapconcat #'identity
                        (rrepo-get-el-files-in-repo install-path))
             " ")
     t t)))

(provide 'rrepo)
;;; rrepo.el ends here.
