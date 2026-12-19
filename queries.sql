-- Query 1: Booking history

select
    bookings.id as booking_id,
    users.name as attendee_name,
    events.id as event_id,
    events.title as event_title,
    bookings.tickets_booked,
    bookings.total_price,
    bookings.status
from bookings
inner join users
    on bookings.attendee_id = users.id
inner join events
    on bookings.event_id = events.id
order by bookings.id asc;


-- Query 2: Events with no booking history.

select
    events.id as event_id,
    events.title,
    events.category
from events
where not exists (
    select 1
    from bookings
    where bookings.event_id = events.id
)
order by events.id asc;


-- Query 3: Available tech events

select
    id as event_id,
    title,
    available_seats,
    price
from events
where category = 'tech'
    and available_seats > 0
    and date >= timestamptz '2027-02-01 09:00:00+06'
order by date asc, id asc;


-- Query 4: Ticket sales and revenue

select
    e.id as event_id,
    e.title,
    count(b.id) as confirmed_bookings,
    sum(b.tickets_booked) as tickets_sold,
    sum(b.total_price) as revenue
from events as e
inner join bookings as b
    on e.id = b.event_id
where b.status = 'confirmed'
group by e.id, e.title
having count(b.id) > 2
order by revenue desc, e.id asc;