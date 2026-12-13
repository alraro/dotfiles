;;; early-init.el --- Loaded before the first frame is drawn  -*- lexical-binding: t; -*-

;; Turn off the GUI chrome here instead of in init.el: doing it before the
;; frame exists avoids a flash of menus and toolbars at startup.
(push '(menu-bar-lines . 0) default-frame-alist)
(push '(tool-bar-lines . 0) default-frame-alist)
(push '(vertical-scroll-bars) default-frame-alist)

;; Start maximized.
(push '(fullscreen . maximized) default-frame-alist)

;;; early-init.el ends here
