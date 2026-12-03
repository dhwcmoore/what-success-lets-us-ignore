type 'a case = { name : string; data : 'a }
type expected = Value of string | Split | Empty

let report title cases observe show assumption admits questions =
  let group_keys = List.map (fun c -> observe c.data) cases |> List.sort_uniq String.compare in
  Printf.printf "\n%s | %s\n" title assumption;
  List.iter (fun key ->
    let same c = String.equal (observe c.data) key in
    let group = List.filter same cases in
    let retained, excluded = List.partition (fun c -> admits c.data) group in
    let names = List.map (fun c -> c.name) excluded |> String.concat ", " in
    Printf.printf "  criterion: %s | retained %d/%d | excluded: %s\n"
      key (List.length retained) (List.length group) (if names = "" then "none" else names);
    let conditions = [
      { Checked.cond_label = "criterion output"; cond_holds = same };
      { Checked.cond_label = assumption; cond_holds = (fun c -> admits c.data) };
    ] in
    List.iter (fun (question, ask, expected) ->
      let answer c = ask c.data in
      let describe c = Printf.sprintf "%s [%s]" c.name (show c.data) in
      let result =
        match Checked.check String.equal cases conditions answer with
        | Checked.Determined (v, witness) ->
            Printf.printf "    %s: determined (%s), e.g. %s\n" question v (describe witness);
            Value v
        | Checked.Underdetermined (a, b) ->
            Printf.printf "    %s: underdetermined (%s -> %s; %s -> %s)\n"
              question (describe a) (answer a) (describe b) (answer b);
            Split
        | Checked.Inconsistent ->
            Printf.printf "    %s: inconsistent (empty class)\n" question;
            Empty
      in
      if result <> expected then failwith (title ^ ": unexpected result for " ^ question)
    ) questions
  ) group_keys

let yes_no b = if b then "yes" else "no"
let every _ = true

let motion () =
  let cases = List.map (fun middle ->
    { name = Printf.sprintf "midpoint %d" middle; data = (0, middle, 0) }
  ) [-3; -2; -1; 0; 1; 2; 3] in
  let observe (start, _, finish) = Printf.sprintf "(x(0), x(4)) = (%d, %d)" start finish in
  let show (start, middle, finish) = Printf.sprintf "x(0,2,4) = (%d,%d,%d)" start middle finish in
  let questions endpoints confined still = [
    "Equal sampled positions?", (fun (a, _, b) -> yes_no (a = b)), endpoints;
    "Stays within two units of the initial position?",
      (fun (a, m, b) -> yes_no (abs (m - a) <= 2 && abs (b - a) <= 2)), confined;
    "Stays at the initial position throughout?",
      (fun (a, m, b) -> yes_no (a = m && a = b)), still;
  ] in
  let run = report "Sampled motion" cases observe show in
  run "No speed assumption" every (questions (Value "yes") Split Split);
  run "Speed at most one unit per time unit"
    (fun (a, m, b) -> abs (m - a) <= 2 && abs (b - m) <= 2)
    (questions (Value "yes") (Value "yes") Split);
  run "Speed zero" (fun (a, m, b) -> a = m && a = b)
    (questions (Value "yes") (Value "yes") (Value "yes"))

type prediction = { fixed : int; announced : int; available : int; recorded : bool; outcome : bool }

let prediction () =
  let case name fixed available =
    { name; data = { fixed; available; announced = 3; recorded = true; outcome = true } }
  in
  let cases = [case "blind before announcement" 1 2;
               case "informed before announcement" 2 1;
               case "informed after announcement" 4 1;
               case "blind with access at announcement" 1 3] in
  let observe p = Printf.sprintf "recorded=%b, outcome=%b" p.recorded p.outcome in
  let show p = Printf.sprintf "fixed=%d, available=%d, announced=%d"
      p.fixed p.available p.announced in
  let questions expected = [
    "Outcome unavailable when statement was fixed?", (fun p -> yes_no (p.fixed < p.available)), expected
  ] in
  let run = report "Prediction" cases observe show in
  run "No information constraint" every (questions Split);
  run "Statement fixed before public announcement"
    (fun p -> p.fixed < p.announced) (questions Split);
  run "Outcome first available at or after announcement and statement fixed before announcement"
    (fun p -> p.announced <= p.available && p.fixed < p.announced) (questions (Value "yes"));
  run "Archive restricted to statements fixed at time zero"
    (fun p -> p.fixed = 0) (questions Empty);
  (* This alternative changes the admitted information condition without
     asserting that public announcement was the first possible disclosure. *)
  run "Independent record places earliest access after fixation"
    (fun p -> p.fixed < p.available) (questions (Value "yes"))

let evaluation () =
  let cases = List.map (fun insufficient ->
    { name = Printf.sprintf "%d insufficient-evidence errors" insufficient;
      data = (5 - insufficient, insufficient) }
  ) [0; 5; 1; 2; 3; 4] in
  let observe (routine, insufficient) = Printf.sprintf "%d/100" (100 - routine - insufficient) in
  let show (routine, insufficient) = Printf.sprintf "routine errors=%d, insufficient-evidence errors=%d"
      routine insufficient in
  let run = report "Evaluation" cases observe show in
  run "Uniform draw over the declared 100-item population" every [
    "Error probability for the specified draw?",
      (fun (r, i) -> Printf.sprintf "%d/100" (r + i)), Value "5/100";
    "Correct on all five insufficient-evidence items?",
      (fun (_, i) -> yes_no (i = 0)), Split;
  ];
  run "Each insufficient-evidence item receives twice the weight of a routine item" every [
    "Error probability for the specified draw?",
      (fun (r, i) -> Printf.sprintf "%d/105" (r + 2 * i)), Split;
  ]

let () = motion (); prediction (); evaluation ()
