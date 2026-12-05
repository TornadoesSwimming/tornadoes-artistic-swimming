-- Staff-only fields for recording the January 23, 2027 evaluation and final selection.
alter table public.artistic_jamunited_2027_commitments
  add column if not exists jan23_evaluation_place integer
    check (jan23_evaluation_place is null or jan23_evaluation_place between 1 and 99),
  add column if not exists selection_status text not null default 'under_review'
    check (selection_status in ('under_review','selected','not_selected'));
