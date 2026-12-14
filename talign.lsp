;;; TALIGN.LSP  -  Align TEXT / MTEXT for older AutoCAD without TEXTALIGN (2014 and earlier)
;;;
;;; Command : TALIGN
;;; Steps   : 1. Select texts
;;;           2. Direction  Vertical (column) / Horizontal (row)
;;;           3. Align      Left/Center/Right  or  Bottom/Middle/Top
;;;           4. Pick reference text (Enter = first selected)
;;;           5. Spacing    Keep / Equal / Distance
;;;
;;; Uses bounding boxes, so any text justification works.
;;; Assumes World UCS and unrotated text. Texts on locked layers are skipped.
;;; One UNDO reverts the whole command.

(vl-load-com)

;; bounding box -> ((minx miny minz) (maxx maxy maxz))
(defun ta:bb (obj / mn mx)
  (vla-getboundingbox obj 'mn 'mx)
  (list (vlax-safearray->list mn) (vlax-safearray->list mx))
)

;; value on the alignment axis
(defun ta:key (bb dir algn)
  (if (= dir "Vertical")
    (cond ((= algn "Left")  (car (car bb)))
          ((= algn "Right") (car (cadr bb)))
          (t (/ (+ (car (car bb)) (car (cadr bb))) 2.0))
    )
    (cond ((= algn "Bottom") (cadr (car bb)))
          ((= algn "Top")    (cadr (cadr bb)))
          (t (/ (+ (cadr (car bb)) (cadr (cadr bb))) 2.0))
    )
  )
)

;; center on the spacing axis
(defun ta:mid (bb dir)
  (if (= dir "Vertical")
    (/ (+ (cadr (car bb)) (cadr (cadr bb))) 2.0)
    (/ (+ (car (car bb)) (car (cadr bb))) 2.0)
  )
)

;; move by dx dy, ignore errors (locked layer etc.)
(defun ta:move (obj dx dy)
  (if (or (/= dx 0.0) (/= dy 0.0))
    (vl-catch-all-apply 'vla-move
      (list obj
            (vlax-3d-point '(0.0 0.0 0.0))
            (vlax-3d-point (list dx dy 0.0))
      )
    )
  )
)

(defun c:TALIGN (/ *error* doc ss dir algn sp dist ref e refval lst i obj n p0 step k d)
  (setq doc (vla-get-activedocument (vlax-get-acad-object)))

  (defun *error* (msg)
    (vla-endundomark doc)
    (if (not (wcmatch (strcase msg) "*CANCEL*,*QUIT*,*BREAK*,*EXIT*"))
      (princ (strcat "\nError: " msg))
    )
    (princ)
  )

  (vla-startundomark doc)

  (if (setq ss (ssget '((0 . "TEXT,MTEXT"))))
    (progn
      ;; direction
      (initget "Vertical Horizontal")
      (setq dir (cond ((getkword "\nDirection [Vertical/Horizontal] <Vertical>: "))
                      ("Vertical")))

      ;; alignment
      (if (= dir "Vertical")
        (progn
          (initget "Left Center Right")
          (setq algn (cond ((getkword "\nAlign [Left/Center/Right] <Left>: "))
                           ("Left")))
        )
        (progn
          (initget "Bottom Middle Top")
          (setq algn (cond ((getkword "\nAlign [Bottom/Middle/Top] <Bottom>: "))
                           ("Bottom")))
        )
      )

      ;; reference text
      (while (not ref)
        (setvar "ERRNO" 0)
        (setq e (entsel "\nPick reference text <first selected>: "))
        (cond
          ((= (getvar "ERRNO") 7) (princ "\nMissed, try again."))
          ((null e) (setq ref (ssname ss 0)))
          ((wcmatch (cdr (assoc 0 (entget (car e)))) "TEXT,MTEXT") (setq ref (car e)))
          (t (princ "\nNot a TEXT/MTEXT, try again."))
        )
      )

      ;; spacing
      (initget "Keep Equal Distance")
      (setq sp (cond ((getkword "\nSpacing [Keep/Equal/Distance] <Keep>: "))
                     ("Keep")))
      (if (= sp "Distance")
        (progn
          (initget 7)
          (setq dist (getdist "\nCenter-to-center distance: "))
        )
      )

      (setq refval (ta:key (ta:bb (vlax-ename->vla-object ref)) dir algn))

      ;; collect (obj . bbox)
      (setq i 0 lst nil)
      (repeat (sslength ss)
        (setq obj (vlax-ename->vla-object (ssname ss i))
              i   (1+ i)
              lst (cons (cons obj (ta:bb obj)) lst))
      )

      ;; 1) align
      (foreach x lst
        (setq d (- refval (ta:key (cdr x) dir algn)))
        (if (= dir "Vertical")
          (ta:move (car x) d 0.0)
          (ta:move (car x) 0.0 d)
        )
      )

      ;; 2) spacing  (column: top -> bottom, row: left -> right)
      (if (and (/= sp "Keep") (> (length lst) 1))
        (progn
          (setq lst
            (vl-sort lst
              (function
                (lambda (a b)
                  (if (= dir "Vertical")
                    (> (ta:mid (cdr a) dir) (ta:mid (cdr b) dir))
                    (< (ta:mid (cdr a) dir) (ta:mid (cdr b) dir))
                  )
                )
              )
            )
          )
          (setq n  (length lst)
                p0 (ta:mid (cdr (car lst)) dir)
                step (if (= sp "Equal")
                       (/ (- (ta:mid (cdr (last lst)) dir) p0) (float (1- n)))
                       (if (= dir "Vertical") (- dist) dist))
                k 0)
          (foreach x lst
            (setq d (- (+ p0 (* k step)) (ta:mid (cdr x) dir))
                  k (1+ k))
            (if (= dir "Vertical")
              (ta:move (car x) 0.0 d)
              (ta:move (car x) d 0.0)
            )
          )
        )
      )

      (princ (strcat "\n" (itoa (sslength ss)) " text(s) aligned."))
    )
  )

  (vla-endundomark doc)
  (princ)
)

(princ "\nTALIGN loaded. Type TALIGN to run.")
(princ)
