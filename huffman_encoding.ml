module CharMap = Map.Make (Char)

type huffman_tree =
  | Leaf of char * int
  | Node of int * huffman_tree * huffman_tree

(* filters string to only include letters and spaces, then counts frequencies *)
let count_frequencies str =
  let is_valid_char c =
    let code = Char.code c in
    c = ' ' || (code >= 65 && code <= 90) || (code >= 97 && code <= 122)
  in
  let update_map acc c =
    if is_valid_char c
    then (
      match CharMap.find_opt c acc with
      | None -> CharMap.add c 1 acc
      | Some count -> CharMap.add c (count + 1) acc)
    else acc
  in
  String.fold_left update_map CharMap.empty str
;;

(* gets the total weight of a given tree *)
let weight tree =
  match tree with
  | Leaf (_, w) -> w
  | Node (w, _, _) -> w
;;

(* finds the alphabetically lowest character in a tree for tie-breaking *)
let rec min_char = function
  | Leaf (c, _) -> c
  | Node (_, left_node, right_node) -> min (min_char left_node) (min_char right_node)
;;

(* compares two trees first by weight, then alphabetically by minimum character *)
let compare_trees t1 t2 =
  let w_cmp = Int.compare (weight t1) (weight t2) in
  if w_cmp <> 0 then w_cmp else Char.compare (min_char t1) (min_char t2)
;;

(* builds the initial sorted list of leaf nodes from the frequency map *)
let build_initial_list frequency_map =
  CharMap.bindings frequency_map
  |> List.map (fun (c, w) -> Leaf (c, w))
  |> List.sort compare_trees
;;

(* inserts a node into a sorted list of trees while maintaining order *)
let rec insert new_node sorted_list =
  match sorted_list with
  | [] -> [ new_node ]
  | h :: t ->
    if compare_trees new_node h <= 0
    then new_node :: sorted_list
    else h :: insert new_node t
;;

(* recursively builds the huffman forest, stopping early if max_steps is reached *)
let rec build_tree max_steps sorted_list =
  if max_steps = Some 0
  then sorted_list
  else (
    match sorted_list with
    | [] -> []
    | [ root ] -> [ root ]
    | left_node :: right_node :: rest ->
      let combined_weight = weight left_node + weight right_node in
      let new_parent = Node (combined_weight, left_node, right_node) in
      let new_list = insert new_parent rest in
      let next_steps =
        match max_steps with
        | None -> None
        | Some n -> Some (n - 1)
      in
      build_tree next_steps new_list)
;;

(* formats a single huffman tree into a string compatible with the forest latex package *)
let rec tree_to_forest node =
  match node with
  | Leaf (c, w) ->
    let display_char =
      if c = ' ' then " " else if c = '\\' then "\\textbackslash" else String.make 1 c
    in
    Printf.sprintf "[{%s\\\\%d}, align=center]" display_char w
  | Node (w, left_node, right_node) ->
    Printf.sprintf "[%d %s %s]" w (tree_to_forest left_node) (tree_to_forest right_node)
;;

(* checks if a tree is a combined node, used for filtering unmerged leaves *)
let is_node tree =
  match tree with
  | Node _ -> true
  | Leaf _ -> false
;;

(* converts the forest to LaTeX, filtering out unmerged leaves unless it's a single leaf *)
let forest_to_latex tree_list =
  let merged_trees = List.filter is_node tree_list in
  let trees_to_render =
    if merged_trees = [] && List.length tree_list = 1 then tree_list else merged_trees
  in
  match trees_to_render with
  | [] -> "[, phantom [No nodes combined yet, align=center, draw=none, fill=none]]"
  | [ single_tree ] -> tree_to_forest single_tree
  | _ ->
    let children = List.map tree_to_forest trees_to_render |> String.concat " " in
    Printf.sprintf "[, phantom %s]" children
;;

(* command-line entry point that parses arguments and triggers the build pipeline *)
let () =
  let argc = Array.length Sys.argv in
  if argc > 1
  then (
    let input_str = Sys.argv.(1) in
    let steps = if argc > 2 then Some (int_of_string Sys.argv.(2)) else None in
    let forest =
      input_str |> count_frequencies |> build_initial_list |> build_tree steps
    in
    print_endline (forest_to_latex forest))
  else print_endline "Error: No arguments provided."
;;
