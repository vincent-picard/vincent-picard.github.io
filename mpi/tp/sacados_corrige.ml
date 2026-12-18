type sacados = {
  poids : int list;
  valeur : int list;
  capacite : int
};;

let exemple = {
  poids = [200; 314; 198; 500; 300];
  valeur = [40; 50; 100; 95; 30];
  capacite = 1000
}

(* somme_prod l1 l2 renvoie la somme des l1[i] * l2[i] *)
let rec somme_prod l1 l2 = match (l1, l2) with
  | ([], []) -> 0
  | (h1::t1, h2::t2) -> (h1 * h2) + somme_prod t1 t2
  | _ -> failwith "somme_prod : longueurs incorrectes"
;;

(* Q1 *)
let verifie inst sol =
  let poids_total = somme_prod inst.poids sol in
  poids_total <= inst.capacite
;;

(* Q2 *)
let cout inst sol =
  somme_prod inst.valeur sol
;;

(* Q3 *)

(* elimine k l renvoie un couple (x, l') où
    x est l'élément d'indice k
    l' est la liste privée de cet élément 
*)
let rec elimine k l = match (k, l) with
  | (_, []) -> failwith "elimine : erreur d'indice"
  | (0, h::t) -> (h, t)
  | (k, h::t) -> let (x, l') = elimine (k - 1) t in
                 (x, h::l')
;;

let range inst k =
  let (px, reste_poids) = elimine k inst.poids in
  let (_, reste_valeurs) = elimine k inst.valeur in
  {
    poids = reste_poids;
    valeur = reste_valeurs;
    capacite = inst.capacite - px

  }
;;

let jette inst k =
  let (_, reste_poids) = elimine k inst.poids in
  let (_, reste_valeurs) = elimine k inst.valeur in
  {
    poids = reste_poids;
    valeur = reste_valeurs;
    capacite = inst.capacite
  }
;;

(* best inst renvoie un triplet (k, p, v) où 
   k est le numéro de l'objet de meilleure rapport valeur/poids
   p est son poids
   v est sa valeur
*)
let rec best lp lv = match (lp, lv) with
  | ([p], [v]) -> (0, p, v)
  | (hp::tp, hv::tv) -> 
            let (k2, pbest2, vbest2) = best tp tv in
            if hv * pbest2 >= vbest2 * hp then
              (0, hp, hv)
            else
              (1 + k2, pbest2, vbest2)
  | ([], []) -> failwith "best : listes vides"
  | _ -> failwith "majoration : pas les bonnes longueurs"
;;

let rec majoration inst =
  if inst.poids = [] then 0 else 
  let (k, pbest, vbest) = best inst.poids inst.valeur in
  if pbest <= inst.capacite then
    vbest + majoration (range inst k)
  else
    (inst.capacite * vbest) / pbest 
;;

let rec bb (s:sacados) vmax vact =
  if List.length s.poids = 0 then
    vact
  else begin
    (* test élagage *)
    if vact + (majoration s) <= vmax then
      (print_string "CUT\n"; -1)
    else begin
      if List.hd s.poids <= s.capacite then begin
        let g = jette s 0 in
        let d = range s 0 in
        let vg = bb g vmax vact in
        let vd = bb d (max vmax vg) (vact + List.hd s.valeur) in
        max vg vd
      end else begin
        let g = jette s 0 in
        bb g vmax vact
      end
    end
  end
;;

bb exemple 0 0;;

let rec bb2 (s:sacados) vmax vact =
  if List.length s.poids = 0 then
    (vact, [])
  else begin
    (* test élagage *)
    if vact + (majoration s) <= vmax then
      (print_string "CUT\n"; (-1, []))
    else begin
      if List.hd s.poids <= s.capacite then begin
        let g = jette s 0 in
        let d = range s 0 in
        let (vg, sacg) = bb2 g vmax vact in
        let (vd, sacd) = bb2 d (max vmax vg) (vact + List.hd s.valeur) in
        if vg > vd then
          (vg, 0::sacg)
        else
          (vd, 1::sacd)
      end else begin
        let g = jette s 0 in
        let (vg, sacg) = bb2 g vmax vact in
        (vg, 0::sacg)
      end
    end
  end
;;

bb2 exemple 0 0;;