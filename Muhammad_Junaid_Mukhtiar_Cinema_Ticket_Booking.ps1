$ErrorActionPreference='Stop'
$student='Muhammad Junaid Mukhtiar'; $roll='19'
$movies=@(
  [pscustomobject]@{Name='The Adventure';Price=500},
  [pscustomobject]@{Name='Mystery Night';Price=650},
  [pscustomobject]@{Name='Comedy House';Price=450},
  [pscustomobject]@{Name='Space Journey';Price=700}
)
$shows=@('12:00 PM','03:00 PM','06:00 PM')
$bookings=[System.Collections.ArrayList]::new(); $nextId=1; $capacity=20
function Read-Choice([string]$prompt,[int]$lo,[int]$hi){
 while($true){ $s=Read-Host $prompt; $n=0
  if([int]::TryParse($s,[ref]$n) -and $n -ge $lo -and $n -le $hi){return $n}
  Write-Host "Please enter a number from $lo to $hi." -ForegroundColor Yellow
 }
}
function Read-Customer{
 while($true){$name=(Read-Host 'Enter customer name').Trim()
  if($name.Length -ge 2 -and $name.Length -le 50 -and $name -match "^[\p{L}][\p{L} .'-]*$"){return $name}
  Write-Host 'Enter 2-50 letters/spaces (apostrophe, period and hyphen allowed).' -ForegroundColor Yellow
 }
}
function Show-Movies{
 Write-Host "`n----------- AVAILABLE MOVIES -----------" -ForegroundColor Cyan
 for($i=0;$i -lt $movies.Count;$i++){Write-Host ('{0}. {1} - Rs {2} per ticket' -f ($i+1),$movies[$i].Name,$movies[$i].Price)}
}
function Show-Shows{
 Write-Host "`n--------------- SHOW TIMES ---------------" -ForegroundColor Cyan
 for($i=0;$i -lt $shows.Count;$i++){Write-Host ('{0}. {1}' -f ($i+1),$shows[$i])}
}
function Remaining([int]$movie,[int]$show){
 $used=0; foreach($b in $bookings){if($b.MovieIndex -eq $movie -and $b.ShowIndex -eq $show){$used += $b.Qty}}
 return ($capacity-$used)
}
function Show-Bookings{
 Write-Host "`n================ ALL BOOKINGS ================" -ForegroundColor Cyan
 if($bookings.Count -eq 0){Write-Host 'No active bookings.';return}
 foreach($b in $bookings){ Write-Host ('ID: {0} | Customer: {1} | Movie: {2} | Time: {3} | Tickets: {4} | Total: Rs {5}' -f $b.Id,$b.Customer,$b.Movie,$b.Time,$b.Qty,$b.Total)}
 Write-Host ('Active bookings: {0}' -f $bookings.Count)
}
while($true){
 Write-Host "`n====================================================" -ForegroundColor Cyan
 Write-Host '           CINEMA TICKET BOOKING SYSTEM' -ForegroundColor Cyan
 Write-Host ("           Student: {0} | Roll: {1}" -f $student,$roll) -ForegroundColor Cyan
 Write-Host '====================================================' -ForegroundColor Cyan
 Write-Host '1. View movies and ticket prices'
 Write-Host '2. View show times'
 Write-Host '3. Check available seats'
 Write-Host '4. Book tickets'
 Write-Host '5. View all bookings'
 Write-Host '6. Cancel booking by ID'
 Write-Host '7. Exit'
 $choice=Read-Choice 'Select option (1-7)' 1 7
 switch($choice){
  1{Show-Movies}
  2{Show-Shows}
  3{Show-Movies;$m=Read-Choice 'Choose movie (1-4)' 1 4;Show-Shows;$s=Read-Choice 'Choose show (1-3)' 1 3
    Write-Host ('Available seats for {0} at {1}: {2} / {3}' -f $movies[$m-1].Name,$shows[$s-1],(Remaining $m $s),$capacity) -ForegroundColor Green}
  4{$customer=Read-Customer; Show-Movies;$m=Read-Choice 'Choose movie (1-4)' 1 4;Show-Shows;$s=Read-Choice 'Choose show (1-3)' 1 3
    $qty=Read-Choice 'Number of tickets (1-5)' 1 5;$free=Remaining $m $s
    if($qty -gt $free){Write-Host ('Only {0} seat(s) remain; booking not created.' -f $free) -ForegroundColor Yellow}
    else{$total=$qty*$movies[$m-1].Price
      $rec=[pscustomobject]@{Id=$nextId;Customer=$customer;MovieIndex=$m;ShowIndex=$s;Movie=$movies[$m-1].Name;Time=$shows[$s-1];Qty=$qty;Total=$total}
      [void]$bookings.Add($rec);$nextId++
      Write-Host "`n----------- BOOKING CONFIRMED -----------" -ForegroundColor Green
      Write-Host ('Booking ID: {0}' -f $rec.Id);Write-Host ('Customer: {0}' -f $rec.Customer)
      Write-Host ('Movie: {0}' -f $rec.Movie);Write-Host ('Show time: {0}' -f $rec.Time)
      Write-Host ('Tickets: {0} | Total: Rs {1}' -f $rec.Qty,$rec.Total)
    }
   }
  5{Show-Bookings}
  6{if($bookings.Count -eq 0){Write-Host 'No booking available to cancel.';break}
    Show-Bookings;$id=Read-Choice 'Enter booking ID to cancel (1-999999)' 1 999999;$target=$null
    foreach($b in $bookings){if($b.Id -eq $id){$target=$b;break}}
    if($null -eq $target){Write-Host 'Booking ID not found.' -ForegroundColor Yellow}
    else{[void]$bookings.Remove($target);Write-Host ('Booking {0} cancelled. {1} seat(s) released.' -f $id,$target.Qty) -ForegroundColor Green}
   }
  7{Write-Host 'Thank you for using Cinema Ticket Booking!';exit 0}
 }
 [void](Read-Host "`nPress Enter to return to main menu")
}
