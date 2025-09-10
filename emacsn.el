;;; emacsn.el --- A manager for your emacsn  -*- lexical-binding: t  -*-

;; Author: Erica Lina Qi (Zenie) <EricaLinaQi@posteo.com>
;; Copyright (C) 2025 Erica Lina Qi <EricaLinaQi@posteo.com>
;;
;; Package-Requires: ((emacs "29.1") (magit "4.0") (ag "0.4"))
;; Keywords: emacs, configurations, development, convenience
;; URL: https://codeberg.org/ZeniesQis/Emacsn.git.el
;; Version: 0.1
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

;;; Provide a way to install and manage multiple Emacs configurations in
;;; order to use and explore them. You can browse, install, magit,
;;; Dired, run, uninstall, or set as default, any configuration,
;;; Configurations will be installed under their name by default but
;;; can be installed under any name within emacsn-home. This makes it possible
;;; to have multiple installations of the same configuration as desired.

;;; Emacsn allows a configuration to be
;;; chosen as 'The default' which can then be installed as 2 separate instances
;;; named 'stable' and 'dev'. The same repository will be used to create
;;; a fresh 'test' instance when asked. The function 'run-test' will delete
;;; the test installation, reinstall it and run it.
;;; This allows work to be done
;;; in a 'dev' instance without danger of breaking the stable instance until
;;; it has been vetted by asking for a test. Testing is simply erasing
;;; the test install, re-cloning it from the repo and running it with
;;; --debug-init.

;;; Using dev, stable and test installs is usually adequate for finding
;;; the most irritating unforeseen errors that happen at startup.

;;; If you like to work on your dev config in a branch you should set
;;; the default emacsn-dev-clone-args to point at your branch.
;;; Clone args can also be set on a configuration basis for those
;;; folks that have multiple branches of their configurations in git.
;;;
;;; If the Clone-backend is Git, Magit is used for cloning, if the backend
;;; is Url 'url-retrieve' is used, for anything else VC is used. The default,
;;; if nil is Git. The functions 'emacsn-vc-status' and 'emacsn-vc-status-this'
;;; will use Magit-status, Dired, and vc-dir in accordance with the
;;; configuration's clone backend.

;;; A configuration can have an install command, ie. Doom has 'bin/install'.
;;; After a successful clone, the install command will be run in the
;;; the cloned directory. This is also super nice for configurations that
;;; have a makefile to set themselves up, or have named themselves poorly
;;; and need to be renamed or unpacked before use.
;;;
;;; The actual Emacsn mode is a derived mode from the tabulate-list mode.
;;; All commands are written to obtain the Id/name from the tabulate-list
;;; but may also be called directly if provided with a name.
;;; By default the emacsn-mode only shows uninstalled configurations. This can
;;; be toggled with 'V'.  There is also emacs-installed-mode which is
;;; only a list of the installed configurations listed by location.
;;; this is where I use emacsn the most. The view between the two modes
;;; can be easily toggled with 'v'.
;;;
;;; Included is a basic list of configurations collected over the years
;;; and from the Emacs Wiki. I left out any of the configurations from
;;; the wiki that were older than 4 years. Also, anything with an overly
;;; complicated or convoluted install process.
;;;
;;; The easiest are a vc/git install that goes into .emacs.d as a init.el and
;;; whatever it wishes to have with it. Literate org configurations can
;;; work well, but it depends on how they've been set up.
;;;
;;; Single files at a url are also easy, but have no readme, and no history.
;;;
;;; After any operations which modify this
;;; list, the default configuration, or the installed configurations,
;;; A new data file will be saved to your chosen emacsn-home. This file
;;; contains the default, the installations, and your list of
;;; configurations. It will be loaded upon startup after the builtin
;;; list. Ensuring that you will have all your settings preserved between
;;; sessions.

;;; Getting Started:

;;;  All that you should need to use emacsn is

;;;  (require 'emacsn)

;;; By default emacsn-home is set to ~/Emacsn. You can use setq to change it
;;; to be whatever you like.

;;; (setq emacsn-home "~/My-Emacsn-home-dir")

;;; You may also wish to run emacsn-setup which will ensure emacsn-home exists and
;;; install the 'gnu' distro which is actually just an empty directory.

;;; (emacsn-setup)

;;; Once Emacsn is in use, the file emacsn-configurations.el will be saved to emacsn-home.
;;; This file contains the default, the emacsn-installations alist and the
;;; emacsn-configurations-list.
;;; It will be reloaded on startup, over-riding the configurations-list
;;; defined in the package.

;;; Emacsn comes pre-configured with many known Emacs configurations and it is
;;; very easy to add new ones with just a git url.


;;; Code:


(defgroup emacsn nil
  "*The Emacsn Emacs configuration manager."
  :prefix "emacsn-"
  :group 'emacs
  :group 'applications)

(defvar emacsn-home "~/Emacsn"
  "The home directory for installations.
To install and maintain Emacs configuration installations.
Also the home of the configurations save file.")

(defvar emacsn-data-file-name "emacsn-data.el"
  "The filename for saved data.
To be stored in \='emacsn-home\=' which contains known configurations and
the current installed list.")

(defvar emacsn-default-configuration "Gnu"
  "The configuration to be used to create the default system installs.
The stable, dev and test installs.")

(defvar emacsn-configurations-list nil
  "The list of configurations as loaded.")

(defvar emacsn-configurations nil
  "The alist of configurations by name.")

(defvar emacsn-buffer nil
  "The current emacsn buffer, if any.")

(defvar emacsn-installed-buffer-name "*emacsn-installed*"
  "The buffer name for shell commands.")

(defvar emacsn-buffer-name "*emacsn*"
  "The buffer name for shell commands.")

(defvar emacsn-command-buffer-name "*emacsn-command*"
  "The buffer name for shell commands.")

(defvar emacsn-download-buffer-name "*emacsn-download*"
  "The buffer name for url retrieval.
For intermediate use by asynchronous retrieval before
writing to the destination file in the callback function.")

(defvar emacsn-submission-address "emacsn-configurations@posteo.com"
  "The address to send configurations.
Configurations received there will be considered for addition
to the master Emacsn database.")

(defvar emacsn-status-values '(unknown works RTM)
  "The list of valid values for configuration status.")

(defvar emacsn-type-values '(personal distro)
  "The list of valid values for configuration types.")

(defvar emacsn-clone-backends (cons 'Url vc-handled-backends)
  "A list of backends to use for cloning an Emacs configuration.
Url, Git, and the rest. For using the retrieval methods of
\='url-retrieve\=', magit, or vc.")

(defvar emacsn-dev-clone-args nil
  "Args to use for cloning for the dev and test installations.
This allows for setting a dev branch if you like to do your Emacs development
in a branch from your stable configuration. ie. -b my-dev-branch")

(defvar emacsn-installations nil
  "Alist of installations. key is configuration name, value is a directory.")

(defvar emacsn-debug-on-init nil
  "Turn on/off the \='--debug-init\=' option for Emacs executions.")

(defvar emacsn-show-installed-configs nil
  "A boolean.
Indicates if installed configurations should be shown in emacsn-mode.")

(defvar emacsn-type-filter nil
  "The value to filter the configurations by type.
If nil, no filtering is done.")

(defvar emacsn-status-filter nil
  "The value to filter the configurations by status.
If nil, no filtering is done.")

(defvar emacsn-local-configuration-duplicates-win t
  "If true, local configurations take precedence over the package's.
Applies if there is a change conflict between the local configuration
definition and the package definition. To allow the package
configurations to take precedence in change conflicts set to nil.")

(require 'tabulated-list)
(require 'map)
(require 'f)
(require 'magit)
(require 'vc)
(require 'url)
(require 'url-parse)
(require 'ag)


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Saving and loading the local data.
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;; By default there are no installations, all original configurations
;; are kept in emacsn-configurations.el which is required below.
;;
;; Once in use the emacsn-installations list and the emacsn-configurations-list are
;;saved locally in emacsn-home.  The configurations are saved as a simple list
;; instead of an alist. This is just for simplicity and clarity of data.
;; Internally, all other functionality including saving, is based on
;; emacsn-configurations which an alist with the name as the key.  The
;; function emacsn-get-config will retrieve the configuration from the alist
;; in a ready to use configuration alist.

;; Upon emacsn-load-data, the emacsn-configuration-list is transformed into emacsn-configurations
;; which is used for everything else.

(defun emacsn-sort (configurations)
  "Sort a list of CONFIGURATIONS into Alphabetical order by name."
  (cl-sort configurations #'string-lessp :key 'car))

(defun emacsn-refresh-and-save ()
  "Refresh the buffer and save the data."
  (interactive)
  (tabulated-list-print t)
  (emacsn-save-data))

(defun emacsn-save-file-name ()
  "Build the save-file name with path to emacsn-home."
  (file-name-concat emacsn-home emacsn-data-file-name))

(defun emacsn-insert-config (config)
  "Extract a key from CONFIG for \='map-insert\='.
Use the name as the key and config as the value
to insert them into the emacsn-configurations alist."
  (map-insert emacsn-configurations
              (alist-get :name config)
              config))

(defun emacsn-make-configuration-cons (config)
  "Make a cons of the CONFIG name and the CONFIG."
  (cons (alist-get :name config) config))

(defun emacsn-remove-dups (configurations)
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

;; insurance. Make sure emacsn-home exists. Install Gnu if it is not there.
;;(emacsn-setup)

(defun emacsn-load-data ()
  "Load the configuration data on startup or use built-in data.
Appends the local configurations-list to the package's
configurations-list, and deletes the duplicates.
Takes a simple list of alists and creates an alist of alists
for easier lookup by name.

Configurations which have change conflicts between the packages
configuration list and the local will be resolved by letting the local
configuration win, according to the setting of
\='emacsn-local-configuration-duplicates-win\='."
  (interactive)

  (let ((master-list emacsn-configurations-list))
    ;; If there is a list of configurations in the home dir, load that.
    (when (f-file? (emacsn-save-file-name))
      (load (emacsn-save-file-name)))

    ;;De-dup the combined lists. if there are changes between the master
    ;;list and the local list, there will remain 2 records, which must
    ;;be resolved for their differences.
    (let ((deduped (delete-dups
                    (if emacsn-local-configuration-duplicates-win
                        (append emacsn-configurations-list
                                master-list)
                      (append master-list
                              emacsn-configurations-list) )) ))
      
      ;; Make the configurations list and remove the
      ;; configurations with change conflicts,
      (setq emacsn-configurations
            (emacsn-remove-dups 
             (emacsn-sort (mapcar 'emacsn-make-configuration-cons
                            deduped)))))))

(defun emacsn-format-install (install-rec)
  "Format a single INSTALL-REC ord as a string to be written to the save file.
Quoting values inside requires rebuilding them from the ground up."
  (format "(\"%s\" . %s)"
          (car install-rec)
          (cdr install-rec)))

(defun emacsn-format-installations ()
  "Create a formatted string of the installations list.
To be used in a setq in the save-file."
  (mapconcat #'(lambda (x) (emacsn-format-install x))
             (emacsn-sort emacsn-installations) "\n"))

(defun emacsn-format-config-cons (property)
  "Format a configuration PROPERTY with quotes or not.
Name, status, and type are single words and are fine without
quotes. It's probably only aesthetic but I like pretty data."
  (let ((pname (car property))
        (pval (cdr property)))
    (if (or (eq pname :name)
            (eq pname :status)
            (eq pname :type))
        
        (format "(%s . %s)"
                pname pval)
      
      (format "(%s . \"%s\")"
              pname pval ))))

(defun emacsn-format-config (config)
  "Format a single CONFIG uration as a string to be written to the save file.
Quoting values inside requires rebuilding them from the ground up."
  (concat "("
          (mapconcat 'emacsn-format-config-cons
                     (cdr config) "\n")
          ")"))

(defun emacsn-format-configurations ()
  "Create a formatted string of the configurations.
To be used in created a save file for the data."
  (mapconcat 'emacsn-format-config
             (emacsn-sort emacsn-configurations) "\n"))

(defun emacsn-format-setq-list (name fn)
  "Format a setq NAME for a stringified list of things, given by FN."
  (concat
   (format
    "(setq %s \n'(" name)
   (funcall fn)
   "\n))\n\n"))

(defun emacsn-save-data ()
  "Save the configurations data for the session.
Create a simple list of alists to reload again."
  (interactive)
  (with-temp-file (emacsn-save-file-name)
    (insert
     (format
      ";;; %s --- The emacsn configurations  -*- lexical-binding:t -*-\n"
      emacsn-data-file-name)
     ";;; Commentary: The save file for emacsn configurations.\n"
     ";;; Code:\n"

     (format "(setq emacsn-default-configuration '%s)\n" emacsn-default-configuration)
     
     (emacsn-format-setq-list "emacsn-installations" 'emacsn-format-installations)
     
     (emacsn-format-setq-list "emacsn-configurations-list" 'emacsn-format-configurations)

     (format
      "(provide \'%s)\n" (file-name-base emacsn-data-file-name))
     (format
      ";;; %s ends here." emacsn-data-file-name))))

(defun emacsn-setup ()
  "Ensure the emacsn-home directory exists and install Gnu if nothing else."
  (interactive)
  (when (not (f-directory? emacsn-home))
    (make-directory emacsn-home))
  (when (not (f-directory? (emacsn-install-dir "Gnu")))
    (emacsn-install "Gnu")))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Load the configurations.
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;; Load the default configurations-list.
(require 'emacsn-configurations)

;; Load the save list in emacsn-home if there is one.
;; This loads the local installations alist and the
;; local configuration-list over-riding the require above.
;; Create the emacsn-configurations alist from emacsn-configurations-list.
(emacsn-load-data)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; helper functions for various things.
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(defun emacsn-get-attr (name config)
  "Retrieve the attribute with keyword NAME from CONFIG."
  (alist-get name config))

(defun emacsn-get-config (name)
  "Get the configuration record for NAME."
  (alist-get name emacsn-configurations))

(defun emacsn-get-id (&optional name)
  "Use NAME, otherwise get the id from the tabulated-list."
  (or name (tabulated-list-get-id)))

;;; filtering by status and type.

(defun emacsn-set-type-filter ()
  "Set the type filter value and refresh."
  (interactive)
  (setq emacsn-type-filter
        (intern (completing-read "Filter Type: "
                                 emacsn-type-values nil t)))
  (tabulated-list-print t))

(defun emacsn-set-status-filter ()
  "Set the status filter value, and refresh."
  (interactive)
  (setq emacsn-status-filter
        (intern (completing-read "Filter Status: "
                                 emacsn-status-values nil t)))
  (tabulated-list-print t))

(defun emacsn-clear-filters ()
  "Clear the type and status-filter-values and refresh."
  (interactive)
  (setq emacsn-type-filter nil
        emacsn-status-filter nil)
  (tabulated-list-print t))

(defun emacsn-filter (configurations)
  "Filter the CONFIGURATIONS by the type and status filter values.
Uses the values as set in \='emacs-type-filter\=' and
\='emacsn-status-filter\=' to filter the configurations given."
  (emacsn-filter-by-type-and-status
   emacsn-type-filter emacsn-status-filter
   configurations))

(defun emacsn-filter-by-type-and-status (type status configurations)
  "Filter the given CONFIGURATIONS by the TYPE and STATUS given.
If TYPE or STATUS is nil, that filter passes."
  (emacsn-filter-by-type
   type
   (emacsn-filter-by-status
    status
    configurations)))

(defun emacsn-filter-by-type (value configurations)
  "Filter CONFIGURATIONS by the type VALUE given.
if nil, the filter is passed through."
  (if value
      (emacsn-get-configs-kv :type value configurations)
    configurations))

(defun emacsn-filter-by-status (value configurations)
  "Filter CONFIGURATIONS by the status VALUE given.
if nil, the filter is passed through."
  (if value
      (emacsn-get-configs-kv :status value configurations)
    configurations))

(defun emacsn-get-configs-kv (key value configurations)
  "Get a list of CONFIGURATIONS with VALUE for KEY."
  (map-filter #'(lambda (_ v)
                  (equal value (alist-get key v)))
              configurations))

;; A side quest, can I, should I just use configurations-list
;; directly and forget all the keyed configs in emacsn-configurations ?
;; it would simplify loading, saving and inserting. On the other
;; hand that all works just fine.

(defun emacsn-get-named-config-du-list (name)
  "Get config with NAME from the config list."
  (emacsn-get-config-du-list :name name))

(defun emacsn-get-config-du-list (key value)
  "Get the first config with KEY and VALUE from the config list."
  (cadr (emacsn-find-configs-du-list key value)))

(defun emacsn-filter-configs-du-list (key value config)
  "Filter a CONFIG, if KEY VALUE is in CONFIG return it."
  (if (equal value (alist-get key config))
      config
    nil))

(defun emacsn-find-configs-du-list (key value)
  "Find all matching configurations in emacsn-configurations-list.
Searching to match each which has this KEY with VALUE."
  (remq nil
        (mapcar
         #'(lambda (c)
             (emacsn-filter-configs-du-list key value c))
         emacsn-configurations-list)))
;;; end research...

(defun emacsn-get-config-from-name (name)
  "Get a configuration from its NAME.
There should only be one. If not, its the first one."
  (cdar
   (emacsn-get-configs-kv :name name emacsn-configurations)))

(defun emacsn-get-config-from-url (url)
  "Get a configuration from its URL.
There should only be one. If not, its the first one."
  (cdar
   (emacsn-get-configs-kv :url url emacsn-configurations)))

(defun emacsn-uninstalled-configurations ()
  "Return a list of uninstalled configurations."
  (map-filter #'(lambda (k _) (not (emacsn-is-installed k)))
              emacsn-configurations))

(defun emacsn-installed-yn (name)
  "Give a Y or n if configuration NAME is installed or not."
  (if (emacsn-is-installed name)
      "Y" "n"))

;; or perhaps a yes/no... I dunno
(defun emacsn-is-installed (name)
  "Just see if there is NAME in the emacsn-installations list."
  (> (length (emacsn-get-installations name)) 0))

(defun emacsn-install-dir (relative-dir)
  "Concatenate emacsn-home and RELATIVE-DIR to create a full installation path."
  (when relative-dir
    (file-name-concat emacsn-home relative-dir)))

(defun emacsn-get-installation-dirs (name)
  "Get a list of all the installation locations for NAME."
  (map-keys (emacsn-get-installations name)))

(defun emacsn-get-installations (name)
  "Get a list of all the installation records for NAME."
  (map-filter #'(lambda (_ v) (equal v name))
              emacsn-installations))

(defun emacsn-toggle-show-installed ()
  "Toggle the value of emacsn-show-installed-configs and refresh."
  (interactive)
  (setq emacsn-show-installed-configs (not emacsn-show-installed-configs))
  (tabulated-list-print t))

(defun emacsn-get-install-directory (&optional name directory)
  "Get the configuration install DIRECTORY for NAME if given.
Defaults to DIRECTORY if given. This happens in the installed
configurations code path where directory is known before name.
Retrieves NAME from the current configuration if not given.

Failing all else, presents a list of installation names to choose
from. Returns nil if there are none."
  
  (let* ((name (emacsn-get-id name))
         (installations (emacsn-get-installation-dirs name)))

    (if (emacsn-is-installed name)
        (cond
         (directory directory)
         ((= (length installations) 1) (car installations))
         ((> (length installations) 1)
          ;; prompt with list in mini-buffer
          (completing-read
           (format "Choose Installation location of %s: " name)
           installations nil t))
         (t nil))
      (emacsn-choose-installation))))

(defun emacsn-choose-installation ()
  "Prompt for an installation.
Presents a selection list of installed configurations.
Returns the directory in emacsn-home or nil if no installed
Configurations exist."
  (if (> (length emacsn-installations) 0)
      (completing-read
       "Choose Installation:"
       (map-keys emacsn-installations) nil t)
    (progn
      (message "No configurations are installed.")
      nil)))

(defun emacsn-check-dir (name)
  "Make sure the install directory of NAME exists."
  (when name
    (let ((dir (emacsn-install-dir name)))
      (if (f-directory? dir)
          t
        (progn
          (message "Install directory %s does not exist." dir)
          nil)))))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; The Emacsn Buffer and mode
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
(defvar-keymap emacsn-mode-map
  :doc "Local keymap for emacsn mode buffers."
  :parent tabulated-list-mode-map
  "A" #'emacsn-ag
  "b" #'emacsn-browse
  "d" #'emacsn-dired
  "D" #'emacsn-toggle-debug-on-init
  "I" #'emacsn-install
  "i" #'emacsn-info
  "k" #'emacsn-remove
  "u" #'emacsn-uninstall
  "n" #'emacsn-add-new
  "r" #'emacsn-run
  "R" #'emacsn-run-installed
  "s" #'emacsn-vc-status
  "S" #'emacsn-set-and-install-defaults
  "t" #'emacsn-run-fresh-test
  "v" #'emacsn-installed-list
  "V" #'emacsn-toggle-show-installed
;;; filtering
  "f t" #'emacsn-set-type-filter
  "f s" #'emacsn-set-status-filter
  "f c" #'emacsn-clear-filters
;;; update attributes.
  "a d" #'emacsn-update-description
  "a n" #'emacsn-update-note
  "a s" #'emacsn-update-status
  "a t" #'emacsn-update-type
  "a c" #'emacsn-update-clone-backend
  "a a" #'emacsn-update-clone-args
  "a i" #'emacsn-update-install-cmd
  "a u" #'emacsn-update-url)

(define-derived-mode emacsn-mode
  tabulated-list-mode "emacsn"
  "The emacsn mode for exploring new configurations.
Displays a list of Emacs configurations so that they
may be browsed, installed, uninstalled, run, and explored.

Provides a method of maintaining stable and development
installs of your favorite configuration, and to run a fresh
test install of it from git using --debug-init before commiting
to an update of your stable installation."
  "Major mode for emacsn."
  (setq-local tabulated-list-format
              ;;(name width sort . props)
              [("name" 14 t)
               ("type" 8 t)
               ("status" 7 nil)
               ("description" 45 nil)
               ;; ("note" 15 nil)
               ("inst" 1 t)])
  (setq-local tabulated-list-entries 'emacsn-format-entries)
  (setq tabulated-list-padding 2
        tabulated-list-sort-key (cons "name" nil))
  (tabulated-list-init-header))

(defun emacsn-format-entries ()
  "Make a list of ids and fields in the tabulated list format."
  ;; (name (name type status description note installed))
  (emacsn-sort
   (mapcar 'emacsn-config-to-row
           (emacsn-filter (if emacsn-show-installed-configs
                        emacsn-configurations
                      (emacsn-uninstalled-configurations))))))

(defun emacsn-config-to-row (config)
  "Reshape the configuration given in CONFIG into a formatted row.
First comes the ID, then the list of field data strings."
  (let-alist config
    (list .:name
          (vector
           (emacsn-propertize :name "%-14s" .:name)
           (emacsn-propertize :type "%-8s"  .:type)
           (emacsn-propertize :status "%-7s" .:status)
           (emacsn-propertize :description "%-45s"
            (if (> (length .:description) 0)
                .:description
              "No Description"))
           ;; (emacsn-propertize :note "%-15s" (or .:note " "))
           (emacsn-propertize :installed-yn "%s" (emacsn-installed-yn .:name))))))

(defun emacsn-list ()
  "The listing command to show a buffer of emacsn configurations.
Should create or switch to a buffer, turn on the
  derived mode, specify the tabulated data, and finally call
  \"tabulated-list-print\" to populate the buffer."
  (interactive)
  (switch-to-buffer (get-buffer-create emacsn-buffer-name))
  (emacsn-mode)
  (use-local-map emacsn-mode-map)
  (tabulated-list-print))


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; The Emacsn installed Buffer and installed-mode
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(defvar-keymap emacsn-installed-mode-map
  :doc "Local keymap for emacsn mode buffers."
  :parent tabulated-list-mode-map
  "A" #'emacsn-ag-this
  "b" #'emacsn-browse-this
  "d" #'emacsn-dired-this
  "D" #'emacsn-toggle-debug-on-init
  "i" #'emacsn-info-this
  "n" #'emacsn-add-new
  "r" #'emacsn-run-this
  "R" #'emacsn-run-installed
  "s" #'emacsn-vc-status-this
  "S" #'emacsn-set-this-and-install-defaults
  "t" #'emacsn-run-fresh-test
  "u" #'emacsn-uninstall-this
  "v" #'emacsn-list
  ;; update the configuration
  "a d" #'emacsn-update-this-description
  "a n" #'emacsn-update-this-note
  "a s" #'emacsn-update-this-status
  "a t" #'emacsn-update-this-type
  "a c" #'emacsn-update-this-clone-backend
  "a a" #'emacsn-update-this-clone-args
  "a i" #'emacsn-update-this-install-cmd
  "a u" #'emacsn-update-this-url)

(define-derived-mode emacsn-installed-mode
  tabulated-list-mode
  "emacsn-installed"
  "Major mode listing of the locally installed emacsn in emacsn-home.

Provides a more succinct interface listing installed emacsn by
install directory rather than configuration name allowing for
direct interaction with installed configurations."
  (setq-local tabulated-list-format
              ;;(name width sort . props)
              [("location" 14 t)
               ("name" 14 t)
               ("type" 8 t)
               ("description" 45 nil)])
  
  (setq-local tabulated-list-entries 'emacsn-format-installed-entries)
  (setq tabulated-list-padding 2
        tabulated-list-sort-key (cons "location" nil))
  (tabulated-list-init-header))

(defun emacsn-format-installed-entries ()
  "Return a list of ids and fields in the tabulated list format."
  ;; (name (name type status description note installed))
  (sort
   (mapcar 'emacsn-installed-config-to-row
           emacsn-installations)))

(defun emacsn-installed-config-to-row (installation)
  "Reshape the configuration given in INSTALLATION into a formatted row.
First comes the ID, then the list of field data strings."
  (let-alist (emacsn-get-config (cdr installation))
    (list (car installation)
          (vector
           (emacsn-propertize :location "%-14s" (car installation))
           (emacsn-propertize :name "%-14s" (cdr installation))
           (emacsn-propertize :type "%-8s"  .:type)
           (emacsn-propertize :description "%-45s"
            (if (> (length .:description) 0)
                .:description
              "No Description"))))))

(defun emacsn-installed-list ()
  "Show a tabulated mode buffer listing the installed emacsn."
  (interactive)
  (switch-to-buffer (get-buffer-create emacsn-installed-buffer-name))
  (emacsn-installed-mode)
  (tabulated-list-print))


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; get a config from the install
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(defun emacsn-install->config-name (&optional install-id)
  "Get the configuration name for the current INSTALL-ID.
If install-id is empty ask the tabulated list for the id."
  (let* ((install-id
          (format "%s"
                  (or install-id
                      (tabulated-list-get-id)))))
    
    (cdr (assoc install-id emacsn-installations))))

(defun emacsn-install->config (&optional install-id)
  "Get the configuration for the current INSTALL-ID."
  (emacsn-get-config (emacsn-install->config-name install-id)))


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Do things with THIS installation of configuration
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(defun emacsn-uninstall-this (&optional install-id)
  "Uninstall an installation knowing its INSTALL-ID."
  ;; install-id is the relative directory
  (interactive)
  (emacsn-uninstall (emacsn-install->config-name install-id)
              (emacsn-get-id install-id)))

(defun emacsn-ag-this (&optional directory)
  "Search with Ag on the current installation DIRECTORY.
Will use DIRECTORY instead if given."
  (interactive)
  (ag (read-string "Search string: ")
      (emacsn-install-dir (emacsn-get-id directory))))

(defun emacsn-browse-this ()
  "Browse this installed configuration by discovering its name."
  (interactive)
  (emacsn-browse (emacsn-install->config-name)))

(defun emacsn-dired-this ()
  "Open Dired on the directory identified by the row id."
  (interactive)
  (emacsn-dired (tabulated-list-get-id)))

(defun emacsn-info-this ()
  "Give info for the configuration installed here."
  (interactive)
  (emacsn-info (emacsn-install->config-name)))

(defun emacsn-format-run-command (directory &optional debug)
  "Run an instance installed at DIRECTORY.
Using --debug-init if DEBUG is t.
Uses the DIRECTORY at the current position in emacsn-installed-list
if not given.

The buffer name for the process will be the emacs-<dir> where
<dir> is the directory name"
  (interactive)
  (format "--init-directory=%s %s"
          (emacsn-install-dir directory)
          (if (or debug emacsn-debug-on-init)
              "--debug-init"
            " ")))

(defun emacsn-run-this (&optional directory debug)
  "Run an instance installed at DIRECTORY.
Using --debug-init if DEBUG is t.
Uses the DIRECTORY at the current position in emacsn-installed-list
if not given.

The buffer name for the process will be the emacs-<dir> where
<dir> is the directory name"
  (interactive)
  (let ((dir (emacsn-get-id directory)))
    (let* ((buffer (format "*emacsn-%s*" dir))
           (args (emacsn-format-run-command dir debug)))
      (start-process dir
                     buffer
                     "emacs"
                     args))))

(defun emacsn-set-this-and-install-defaults (&optional directory)
  "Set the current configuration at install location to the default.
Retrieves the configuration name from the installation DIRECTORY
of the current insallation or DIRECTORY if given.

Install new stable and dev installations with this configuration."
  (emacsn-set-and-install-defaults (emacsn-install->config-name directory)))

(defun emacsn-vc-status-this (&optional directory)
  "Open \='magit-status\=', \='vc-dir\=' or \='Dired\=' in DIRECTORY.
Retrieves the DIRECTORY from the current position
in the emacsn-installed-list if not given.

The installation directory is opened in various ways in accordance
with the type of version control used.

\='Dired\=' is used if the configuration has no url.
\='magit-status\=' is used if the configuration uses Git.
\='Dired\=' is used if the configuration uses the Url retrieve method.
\='vc-dired\=' is used if the configuration uses any other version
control backend."
  (interactive)
  (let* ((dir (emacsn-get-id directory))
         (install-dir (emacsn-install-dir dir))
         (config (emacsn-install->config dir))
         (url (emacsn-get-attr :url config))
         (vc-backend (emacsn-get-attr :clone-backend config)))

    (if (not url)
        (dired install-dir)
      (if (or (not vc-backend)
              (equal vc-backend "Git"))
          (magit-status-setup-buffer install-dir)
        (if (equal vc-backend "Url")
            (dired install-dir)
          (vc-dir install-dir))))))

(defun emacsn-update-this-type ()
  "Update type for this install."
  (interactive)
  (emacsn-update-type (emacsn-install->config-name)))

(defun emacsn-update-this-status ()
  "Update status for this install."
  (interactive)
  (emacsn-update-status (emacsn-install->config-name)))

(defun emacsn-update-this-description ()
  "Update description for this install."
  (interactive)
  (emacsn-update-description (emacsn-install->config-name)))

(defun emacsn-update-this-note ()
  "Update note for this install."
  (interactive)
  (emacsn-update-note (emacsn-install->config-name)))

(defun emacsn-update-this-clone-backend ()
  "Update clone-backend for this install."
  (interactive)
  (emacsn-update-clone-backend (emacsn-install->config-name)))

(defun emacsn-update-this-clone-args ()
  "Update clone-args for this install."
  (interactive)
  (emacsn-update-clone-args (emacsn-install->config-name)))

(defun emacsn-update-this-install-cmd ()
  "Update install-cmd for this install."
  (interactive)
  (emacsn-update-install-cmd (emacsn-install->config-name)))

(defun emacsn-update-this-url ()
  "Update url for this install."
  (interactive)
  (emacsn-update-url (emacsn-install->config-name)) )


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Faces
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;; (propertize value-string 'face `( :foreground ,color))

(defun emacsn-propertize (field-name fmt value)
  "Format the VALUE with FMT and propertize acording to the FIELD-NAME."
  (propertize
   (format fmt value) 'face (emacsn-get-face field-name value)))

(defun emacsn-get-face (field-name text)
  "Get the desired face for the FIELD-NAME with value of TEXT."
  (cond
   ((eq field-name :name) 'emacsn-name-face)
   ((eq field-name :location) 'emacsn-location-face)
   ((eq field-name :description) 'emacsn-description-face)
   ((eq field-name :note) 'emacsn-note-face)
   
   ((eq field-name :type) (emacsn-give-type-face text))
   ((eq field-name :status) (emacsn-give-status-face text))
   ((eq field-name :installed-yn) (emacsn-give-installed-yn-face text))))

(defun emacsn-give-type-face (text)
  "Return the proper face for the value of TEXT in the Type Field."
  (if (equal text 'personal)
      'emacsn-type-personal-face
    'emacsn-type-distro-face))

(defun emacsn-give-status-face (text)
  "Return the proper face for the value of TEXT in the Status Field."
  (if (equal text 'works)
      'emacsn-status-works-face
    (if (equal text 'unknown)
        'emacsn-status-unknown-face
      'emacsn-status-rtm-face)))

(defun emacsn-give-installed-yn-face (text)
  "Return the proper face for the value of TEXT in the y/n install Field."
  (if (equal text "Y")
      'emacsn-install-y-face
    'emacsn-install-n-face))

(defface emacsn-name-face
  '((t :inherit font-lock-function-name-face))
  "Face for the name field."
  :group 'emacsn-faces)

(defface emacsn-location-face
  '((t :inherit dired-directory-face))
  "Face for the name field."
  :group 'emacsn-faces)

(defface emacsn-type-distro-face
  '((t :inherit font-lock-comment-face))
  "Face for the type filed with a value of distro."
  :group 'emacsn-faces)

(defface emacsn-type-personal-face
  '((t :inherit font-lock-string-face))
  "Face for the type field with a value of personal."
  :group 'emacsn-faces)

(defface emacsn-status-works-face
  '((t :inherit success))
  "Face for the status field with a value of works."
  :group 'emacsn-faces)

(defface emacsn-status-unknown-face
  '((t :inherit error))
  "Face for the status field with the unknown value."
  :group 'emacsn-faces)

(defface emacsn-status-rtm-face
  '((t :inherit warning))
  "Face for the status field with the RTM value."
  :group 'emacsn-faces)

(defface emacsn-description-face
  '((t :inherit font-lock-doc-face))
  "Face for the description field."
  :group 'emacsn-faces)

(defface emacsn-note-face
  '((t :inherit font-lock-comment-face))
  "Face for the note field."
  :group 'emacsn-faces)

(defface emacsn-install-name-face
  '((t :inherit font-lock-function-name-face))
  "Face for the install-directory field."
  :group 'emacsn-faces)

(defface emacsn-install-y-face
  '((t :inherit success))
  "Face for the install yes-no field."
  :group 'emacsn-faces)

(defface emacsn-install-n-face
  '((t :inherit warning))
  "Face for the install yes-no field."
  :group 'emacsn-faces)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Actions
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;; Dont switch automatically to the the *emacsn-command* buffer.
(add-to-list 'display-buffer-alist
             (cons (lambda (bufname _action)
                     (string= bufname emacsn-command-buffer-name))
                   (cons 'display-buffer-pop-up-window
                         '((inhibit-same-window . t)))))

;; for clone and emacs commands.
(defun emacsn-command (command &optional async display)
  "Run a A COMMAND string with ASYNC, or not, at emacsn-home.
DISPLAY the emacsn-command buffer if true."
  (when (> (length command) 0)
    (message "Executing: %s" command)
    
    (when display
      (get-buffer-create emacsn-command-buffer-name)
      (display-buffer emacsn-command-buffer-name))
    
    ;; (let ((command (format "cd %s; %s" emacsn-home command))))
    (if async
        (async-shell-command  command emacsn-command-buffer-name)
      (progn
        (shell-command  command emacsn-command-buffer-name)))))

(defun emacsn-clone-args (name clone-args &optional destination)
  "Give the CLONE-ARGS as set for NAME and DESTINATION.
Dev and Test installs have a potentially different setting as given
in the variable emacsn-dev-clone-args, all others will default to the
configuration's setting or empty string."
  (let* ((destination (or destination name))
         (dev (or (equal destination "dev")
                  (equal destination "test")))
         (clone-args (or clone-args nil)))
    
    (if dev
        (or emacsn-dev-clone-args
            clone-args)
      clone-args)))

(defun emacsn-run-post-install-cmd (install-cmd)
  "Run the post INSTALL-CMD in the current default directory."
  (when (and install-cmd
             (length install-cmd))
    (emacsn-command install-cmd t t)))

(defun emacsn-post-install ()
  "Function to use as a magit-post-clone-hook.

Magit sets the \='default-directory\=' to the clone directory
before running its hooks.

Retrieves the remote url with magit, and then finds the configuration
with that url.

Uses the current default directory to determine the install
directory name to update the emacsn-installations list.

If there is an install-cmd it will be run in the current
\='default-directory\=' which Magit sets before running the post
clone hooks."

  (let* ((split-path (reverse (file-name-split default-directory)))
         (dir (cadr split-path))
         (url (magit-get "remote" "origin" "url"))
         (config (emacsn-get-config-from-url url))
         (name (alist-get :name config))
         (install-cmd (alist-get :install-cmd config)))

    ;; only do something if we've caught our own clone.
    (when config
      (emacsn-add-install-dir name dir)

      (emacsn-run-post-install-cmd
       (emacsn-augment-post-install-cmd install-cmd dir)))))

(add-hook 'magit-post-clone-hook 'emacsn-post-install)

(defun emacsn-install (&optional name destination)
  "Install configuration with NAME to Emacsn home by using it's clone-backend.
If not given, the Name will be retrieved with \"tabulated-list-get-id\".
If DESTINATION is given it will be placed there.
If no DESTINATION is given, it will be prompted for with the NAME as
the default value.

If NAME is not given, the current configuration will be used.
If DESTINATION is not given, the configuration NAME will be used.

If the CLONE-BACKEND is Git, magit-clone is used, otherwise vc-clone
will be used. In the case of magit-clone, the insertion into the
emacsn-installations list and the INSTALL-CMD for the
configuration will be run as a post-clone hook.  No such mechanism
is available for vc-clone.

Adds the DESTINATION and NAME entry to the emacsn-installations list."
  (interactive)

  (let* ((.name (emacsn-get-id name))
         (.destination
          (or destination
              (read-no-blanks-input
               "Installation directory: "
               (format "%s" .name))))
         (.install-dir (emacsn-install-dir .destination)))
    
    (let-alist (emacsn-get-config .name)

      ;; if no url create the directory.
      ;; Accomodates an empty gnu install.
      ;; Run it with debug if the install dir is 'test'.
      (if (not .:url)
          (when (not (f-directory? ..install-dir))
            (make-directory ..install-dir t)
            (emacsn-add-install-dir (intern name) ..destination)
            (when (equal "test" ..destination)
              (emacsn-run-this ..destination t)))

        (if (equal "Url" .:clone-backend)
            (emacsn-install-with-url
             .:url .:name
             ..destination .:install-cmd)
          
          (if (or (not .:clone-backend)
                  (equal "Git" .:clone-backend))
              
              (magit-clone-regular .:url
                                   (emacsn-install-dir ..destination)
                                   (emacsn-clone-args .:name
                                                .:git-clone-args
                                                ..destination))
            (emacsn-install-with-vc .:name
                              .:url
                              .:clone-backend
                              ..destination
                              .:install-cmd)))))))

(defun emacsn-augment-post-install-cmd (install-cmd dir)
  "Add a test run to the INSTALL-CMD if DIR is test.
This is an easy cheat to run the installation automatically after an
install. The test install is the most important one to do this so we
just look and add it if thats what we are installing.

If everything was synchronous it would be a lot easier. Magit clone is
asynchronous and so is the install-cmd. So we just tack on to the tail.

It would be better if the install command was a process and had a post
run hook..."
  
  (if (equal dir "test")
      (format "%s; emacs %s"
              install-cmd
              (emacsn-format-run-command dir t))
    install-cmd))

(defun emacsn-install-with-vc (name url backend dir install-cmd)
  "Clone repo NAME at URL with BACKEND at DIR.
If the target directory exists after cloning, then
add the installation entry to emacsn-installations and
run the INSTALL-CMD if there is one."
  (let ((install-dir (emacsn-install-dir dir)))
    
    (vc-clone url
              (intern backend)
              install-dir)
    
    ;; The install directory exists, add it to the installations.
    ;; and run its install command if it has one.
    (when (f-directory? install-dir)
      (emacsn-add-install-dir name dir)
      
      (let ((default-directory install-dir))
        (emacsn-run-post-install-cmd
         (emacsn-augment-post-install-cmd
          install-cmd dir))))))

(defun emacsn-install-with-url (url name dir install-cmd)
  "Retrieve a url synchronously from URL.
Save in it's filename under emacsn-home/ DIR.
Add an install entry fo NAME and DIR"
  
  (let ((this-buffer (current-buffer))
        (install-dir (emacsn-install-dir dir)))
    (set-buffer (get-buffer-create emacsn-download-buffer-name))
    
    (with-current-buffer (url-retrieve-synchronously url)
      (let* ((obj (url-generic-parse-url url))
             (path (directory-file-name
                    (car (url-path-and-query obj))))
             (file-path (file-name-concat
                         install-dir
                         (file-name-nondirectory path))))
        
        (if (not (f-directory? install-dir))
            (make-directory install-dir))
        (goto-char (point-min))
        (search-forward "\n\n")
        (write-region (point) (point-max) file-path)
        ;; (current-buffer)

        (message "Saved %s" file-path)))

    (set-buffer this-buffer)
    ;; Add install record.
    (emacsn-add-install-dir name dir)

    (let ((default-directory install-dir))
      (emacsn-run-post-install-cmd
       (emacsn-augment-post-install-cmd
        install-cmd dir)))))

(defun emacsn-uninstall (&optional name directory)
  "Un-install the given configuration of NAME at DIRECTORY.
If NAME and DIRECTORY are not given, the NAME of the current
configuration will be used.

If DIRECTORY is not given, installations will be searched,
giving a choice of installation directories if more than
one exists."
  (interactive)

  (let* ((name (emacsn-get-id name))
         (dir (emacsn-get-install-directory name directory)))

    (when dir
      (when (yes-or-no-p
             (format "Really uninstall %s from %s ?" name dir))
        
        (emacsn--delete-install (emacsn-install-dir dir))
        (emacsn-rm-install-dir name dir)))))

(defun emacsn-make-string-list (slist)
  "Take a list, SLIST, of symbols and make a list of strings."
  (mapcar #'(lambda (x) (format "%s" x)) slist))

(defun emacsn--delete-install (directory-path)
  "Uninstall the configuration installed in DIRECTORY-PATH.
Remove the install directory with its fully qualified name."
  (when (f-directory? directory-path)
    (delete-directory directory-path t)))

(defun emacsn-re-install (&optional name)
  "Un-install and Re-install an installed configuration with NAME.
Uses the current configuration if NAME is not given."
  (interactive)
  (let ((name (emacsn-get-id name)))
    (emacsn-uninstall name)
    (emacsn-install name)))

(defun emacsn-uninstall-all (&optional name)
  "Uninstall any installations of configuration with NAME.
If name is not given uses the configuration at the current pos."
  (let* ((name (emacsn-get-id name))
         (installs (emacsn-get-installations name)))
    (when (> (length installs) 0)
      (when (yes-or-no-p
             (format
              "Really delete all installations of %s ? "
              name))
        
        (mapcar #'(lambda (x)
                    (emacsn--delete-install (emacsn-install-dir (car x)) )
                    (emacsn-rm-install-dir (cdr x) (car x)))
                installs)))))

(defun emacsn-ag (&optional name directory)
  "Search an installation with Ag, the Silver Searcher.
If NAME or DIRECTORY is given it will use those.
The default is to use ID/NAME of the current row to find
a potential installation target."
  (interactive)
  (let* ((name (emacsn-get-id name))
         (dir (or directory (emacsn-get-install-directory name))))
    (emacsn-ag-this dir)))

(defun emacsn-remove (&optional name)
  "Remove current id or NAME from emacsn-configurations.
Uninstall all installations of NAME.
If name is not given uses the configuration at current position."
  (interactive)
  
  (let ((name (emacsn-get-id name)))
    (when (yes-or-no-p
           (format
            "Really remove %s from emacsn ? "
            name))
      (emacsn-uninstall-all name)
      (setq emacsn-configurations
            (assoc-delete-all name emacsn-configurations))))
  (emacsn-refresh-and-save))

(defun emacsn-browse (&optional name)
  "Browse the url for the configuration with NAME.
If NAME is not given, uses the configuration at current position."
  (interactive)
  (let-alist (emacsn-get-config (emacsn-get-id name))
    (if .:url
        (browse-url .:url)
      (message "There is no URL for %s."
               (emacsn-get-id name)))))


(defun emacsn-dired (&optional directory)
  "Open Dired on the configuration's install DIRECTORY."
  (interactive)
  (let ((dir (or directory
                 (emacsn-get-install-directory))))
    (if (and dir
             (emacsn-check-dir dir))
        (dired (emacsn-install-dir dir))
      (message "Install directory does not exist."))))

(defun emacsn-info (&optional name)
  "Show all information known about the config identified by NAME.
If name is not given uses the configuration at the current position."
  (interactive)
  (let-alist (emacsn-get-config (emacsn-get-id name))
    (message (concat (format "ID: %s\n" (tabulated-list-get-id))
                     (format "Name: %s\n" .:name)
                     (format "Description: %s\n" .:description)
                     (format "Repo: %s\n" .:url)
                     (format "Note: %s\n" .:note)
                     (format "Type: %s\n" .:type)
                     (format "Status: %s\n" .:status)
                     (format "Clone backend: %s\n"
                             (or .:clone-backend "Git"))
                     (format "Git Clone-args: %s\n"
                             (or .:git-clone-args " "))
                     (format "install-cmd: %s\n"
                             (or .:install-cmd " "))
                     (format "Installations: %s"
                             (or (emacsn-get-installation-dirs .:name)
                                 "None"))))))

;; Need to flesh this out, possibly with a transient.
;; follow the model of the emacsn script to get the most important
;; parts first.
;; It would be nice to build the emacs command with a transient.
(defun emacsn-run (&optional name directory debug)
  "Run an instance of NAME installed at DIRECTORY.
Using --debug-init if DEBUG is t.
Uses configuration at current position if NAME is not given."
  (interactive)
  (let* ((name (emacsn-get-id name))
         (dir (emacsn-get-install-directory name directory)))

    (if dir
        (emacsn-run-this dir debug)
      (message "Nothing to run."))))

(defun emacsn-run-installed ()
  "Run one of the installed configurations.
Prompts for the installation from a selection list
of installs."
  (interactive)
  (let ((install-dir
         (emacsn-choose-installation)))
    (when install-dir
      (emacsn-run-this install-dir))) )

(defun emacsn-vc-status (&optional name directory)
  "Open \='magit-status\=', \='vc-dir\=' or \='Dired\=' on install.
Uses NAME and DIRECTORY if given.
Uses the NAME at current position otherwise."
  (interactive)
  (let* ((name (emacsn-get-id name))
         (dir (emacsn-get-install-directory name directory)))

    (if dir
        (emacsn-vc-status-this dir)
      (message "No Installation at %s." dir))))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Manipulate configuration entries and add new ones.
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(defun emacsn-add-install-dir (name &optional dir)
  "Add the install DIR and NAME to the emacsn-installations alist.
Uses NAME if DIR is not given."
  (setq emacsn-installations
        (map-insert emacsn-installations
                    (format "%s" (or dir name))
                    name))
  (emacsn-refresh-and-save))

(defun emacsn-rm-install-dir (name &optional dir)
  "Remove the install DIR and NAME from emacsn-installations alist."
  (let ((dir (or dir (format "%s" name))))
    (setq emacsn-installations (assoc-delete-all dir emacsn-installations)))
  (emacsn-refresh-and-save))

(defun emacsn-mail-configuration (name &optional address)
  "Mail configuration with NAME to ADDRESS if given.
Send to the emacsn configuration submission email otherwise.
This is to simplify the submission of new configurations to
the master list of configurations."
  (interactive)
  (let* ((name (emacsn-get-id name))
         (config (emacsn-get-config name)))

    (mail)
    (mail-to) (insert (or address emacsn-submission-address))
    (mail-subject) (insert "A new configuration for Emacsn.")
    (mail-text) (insert (format "%s" config))
    (mail-send)))

(defun emacsn-move-to-name (name &optional next)
  "Move point to row with entry for NAME.
if NEXT is true move forward one line, otherwise
go to point min."
  (if next
      (forward-line)
    (point-min))
  (if (equal (tabulated-list-get-id) name)
      nil
    (emacsn-move-to-name name t)))

(defun emacsn-add-new ()
  "Interactively add a new configuration.
This does not prompt for clone-args as it is an unusual need.
Use the emacsn-update-clone-args function as needed."
  (interactive)
  (let* ((name (intern (read-no-blanks-input "Configuration Name: ")))
         (config
          (list (cons :name name)
                (emacsn-read-str->cons :url "URL: ")
                (emacsn-read-selection->cons :type
                 "Select the Type: "
                 emacsn-type-values)
                (emacsn-read-selection->cons :status
                 "Select the Status: "
                 emacsn-status-values)
                (emacsn-read-selection->cons :clone-backend
                 "Select the Clone backend: "
                 emacsn-clone-backends)
                (emacsn-read-str->cons :install-cmd
                 "Installation comand to execute after clone: ")
                (emacsn-read-str->cons :description "Description: ")
                (emacsn-read-str->cons :note "Note: "))))
    (setq emacsn-configurations (emacsn-insert-config config))
    (emacsn-refresh-and-save)
    ;; Go find it in the re-rendered list.
    (emacsn-move-to-name name)))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Getting inputs to update a configuration entry.
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;


(defun emacsn-read-str->cons (key prompt &optional value)
  "Prompt for input using PROMPT and value, create a cons with KEY."
  (cons key (read-string prompt value)))

(defun emacsn-read-selection->cons (key prompt selections)
  "Prompt for input using PROMPT and SELECTIONS, create a cons with KEY."
  (cons key (intern (completing-read prompt selections nil t))))

(defun emacsn-update-cons (name key prompt &optional selections value)
  "Update a cons for NAME and KEY using PROMPT, SELECTIONS and VALUE.
Prompt as appropriate for strings or a select list creating
a cons and updating the configuration of NAME with the new value."
  (if selections
      (emacsn-update-config name key
                      (completing-read prompt selections nil t))
    (emacsn-update-config name key
                    (read-string prompt value)))
  (emacsn-refresh-and-save))

;;; Status and Type are Select lists.
(defun emacsn-update-status (&optional name)
  "Update the Status for the configuration of NAME.
Uses configuration at current position if NAME not given."
  (interactive)
  (emacsn-update-cons (emacsn-get-id name)
                :status
                "Status of Configuration ?:"
                emacsn-status-values))

(defun emacsn-update-type (&optional name)
  "Update the type for the configuration of NAME.
Uses configuration at current position if NAME is not given."
  (interactive)
  (emacsn-update-cons (emacsn-get-id name)
                :status
                "Type of Configuration ?: "
                emacsn-type-values))

(defun emacsn-update-clone-backend (&optional name)
  "Update the vc-clone-backend for configuration of NAME.
Uses configuration at current position if NAME is not given."
  (interactive)
  (emacsn-update-cons (emacsn-get-id name)
                :clone-backend
                "Clone Backend: "
                emacsn-clone-backends))

;; The rest are strings ;;;;;;;;;;;;;;;;;;;
(defun emacsn-update-clone-args (&optional name)
  "Update the git-clone-args used with magit for configuration of NAME.
The most likely value would be a branch such as
--branch my-dev-branch.
Uses configuration at current position if NAME is not given."
  (interactive)
  (emacsn-update-cons (emacsn-get-id name)
                :git-clone-args
                "Clone Args for Magit: "))

(defun emacsn-update-url (&optional name)
  "Update the url for the configuration of NAME.
Uses configuration at current position if NAME is not given."
  (interactive)
  (let* ((name (emacsn-get-id name))
         (config (emacsn-get-config name))
         (url (emacsn-get-attr :url config)))
    (emacsn-update-cons name
                  :url
                  "Repo URL: "
                  nil
                  url)))

(defun emacsn-update-description (&optional name)
  "Update the description for the configuration of NAME.
Uses configuration at current position if NAME is not given."
  (interactive)
  (emacsn-update-cons (emacsn-get-id name)
                :description
                "Description: "))

(defun emacsn-update-note (&optional name)
  "Update the the note for the configuration with NAME."
  (interactive)
  (emacsn-update-cons (emacsn-get-id name)
                :note
                "Note: "))

(defun emacsn-update-install-cmd (&optional name)
  "Update the the install-cmd for the configuration with NAME.
The install-cmd will be run after cloning inside the destination
directory of the clone.
Uses configuration at current position if NAME is not given."
  (interactive)
  (emacsn-update-cons (emacsn-get-id name)
                :install-cmd
                "Install command to run after cloning: "))

(defun emacsn-update-config (name key value)
  "Create a new configuration from NAME with the KEY and VALUE given.
Copy the named configuration, and replace or add the key value entry.
Remove the named configuration from the emacsn-configurations and add the new
one back in."
  (let* ((config (emacsn-get-config name))
         (config (assoc-delete-all key
                                   config))
         (configurations (assoc-delete-all name emacsn-configurations)))
    (setq emacsn-configurations
          (map-insert configurations
                      name
                      (map-insert config key value))))
  (emacsn-refresh-and-save))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; The default stable, dev and test installs
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(defun emacsn-set-default (&optional name)
  "Set the configuration NAME for the default configurations.
This will be the configuration used to create \='stable\=' and
\='dev\=' installs. If name is not given, ask
for the name from the tabulated-list in the mode.
Uses configuration at current position if name not given."
  (interactive)
  (setq emacsn-default-configuration (emacsn-get-id name))
  (message "Set the Default Emacsn configuration to %s"
           emacsn-default-configuration)
  (emacsn-save-data))

(defun emacsn-set-and-install-defaults (&optional name)
  "Set and install the default configurations with NAME.
Installs the stable, dev installs.
Uses the configuration at the current position if NAME is not given."
  (interactive)
  (let ((name (emacsn-get-id name)))
    
    (when (yes-or-no-p
           (format
            "Do you really want to create fresh stable,
dev installations using %s ?" name))
      
      (emacsn-set-default name)
      (emacsn-replace-defaults))))

(defun emacsn-install-defaults (&optional name)
  "Create the default configuration stable and dev installations.
Setting NAME as the default if given.
Removes previously installed configurations of stable, dev and
test if they exist. Does not install a new test as that will
happen when a fresh test is run."
  (interactive)

  (emacsn-uninstall-defaults)

  (when name
    (emacsn-set-default name))
  
  (emacsn-install emacsn-default-configuration "stable")
  (emacsn-install emacsn-default-configuration "dev"))

(defun emacsn-uninstall-defaults ()
  "Remove the default stable and dev configurations."
  (emacsn-uninstall-a-default emacsn-default-configuration "stable")
  (emacsn-uninstall-a-default emacsn-default-configuration "dev")
  (emacsn-uninstall-a-default emacsn-default-configuration "test"))

(defun emacsn-uninstall-a-default (name dir)
  "Uninstall the default stable, dev or test configuration of NAME at DIR.
This just does the deed and doesn't ask for confirmation."
  (emacsn--delete-install (emacsn-install-dir dir))
  (emacsn-rm-install-dir name dir))

(defun emacsn-replace-defaults (&optional name)
  "Replace stable & dev installations with the configuration of NAME.
setting it as the default, for use as test.
If NAME is not given, the current configuration will become the new
default."
  (interactive)
  (emacsn-uninstall-defaults)
  (emacsn-install-defaults name))

(defun emacsn-run-fresh-test ()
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
  (emacsn-uninstall-a-default emacsn-default-configuration "test")
  (emacsn-install emacsn-default-configuration "test"))

(defun emacsn-toggle-debug-on-init ()
  "Toggle the value of debug on init.
Allows any run to have the --debug-init flag added to the Emacs command."
  (setq emacsn-debug-on-init (not emacsn-debug-on-init)))

(provide 'emacsn)
;;; emacsn.el ends here.
