/*
 * batch-task counts (how many log entries does a task have per batch)
 */
-- select Count = Count, Instances = count(*)
-- from (
--     select BatchRef, TaskRef, Count = count(*)
--     from dbo.atbl_Integrations_ScheduledTasksConfigGroupTasks_Logs_General with (nolock) 
--     group by BatchRef, TaskRef
-- ) T
-- group by Count

/*
 * Pipeline-Step Error Counts
 */
-- declare @NameSearchPattern nvarchar(256) = '%ProArc Documents%'
-- select GroupRef = PrimKey
-- into #PipelineSelection
-- from dbo.atbl_Integrations_ScheduledTasksConfigGroups with (nolock)
-- where Name like @NameSearchPattern
-- select
--     PipelineName = Pipeline.Name,
--     Step.SequenceOrder,
--     StepName = Step.Name,
--     ErrorMessage = T.ErrorMsg,
--     T.Count
-- from
--     (
--         select L.GroupRef, L.TaskRef, L.ErrorMsg, Count = count(*)
--         from
--             dbo.atbl_Integrations_ScheduledTasksConfigGroupTasks_Logs_General L with (nolock)
--             join #PipelineSelection P
--                 on P.GroupRef = L.GroupRef
--         where ErrorMsg is not null
--         group by L.GroupRef, L.TaskRef, L.ErrorMsg
--     ) T
--     join dbo.atbl_Integrations_ScheduledTasksConfigGroups AS Pipeline WITH (NOLOCK)
--         on T.GroupRef = Pipeline.PrimKey
--     join dbo.atbl_Integrations_ScheduledTasksConfigGroupTasks AS Step WITH (NOLOCK)
--         on T.TaskRef = Step.PrimKey
-- order by
--     Count desc,
--     PipelineName,
--     Step.SortOrder

/*
 * Monthly Error Counts
 */
declare @NameSearchPattern nvarchar(256) = '%ProArc Documents%'
select GroupRef = PrimKey
into #PipelineSelection
from dbo.atbl_Integrations_ScheduledTasksConfigGroups with (nolock)
where Name like @NameSearchPattern
select
    Count = count(*),
    Logged = convert(nvarchar(7), LogDateTime)
from (
    select
        PipelineName = Pipeline.Name,
        Step.SequenceOrder,
        StepName = Step.Name,
        StepSortOrder = Step.SortOrder,
        ErrorMessage = L.ErrorMsg,
        LogDateTime = L.Created
    from
        dbo.atbl_Integrations_ScheduledTasksConfigGroupTasks_Logs_General L with (nolock)
        join #PipelineSelection S
            on S.GroupRef = L.GroupRef
        join dbo.atbl_Integrations_ScheduledTasksConfigGroups AS Pipeline WITH (NOLOCK)
            on L.GroupRef = Pipeline.PrimKey
        join dbo.atbl_Integrations_ScheduledTasksConfigGroupTasks AS Step WITH (NOLOCK)
            on L.TaskRef = Step.PrimKey
    where
        L.ErrorMsg is not null
        and L.Created > dateadd(year, -1, cast(getdate() as date))
    ) T
group by
    convert(nvarchar(7), LogDateTime)
order by
    convert(nvarchar(7), LogDateTime) desc
