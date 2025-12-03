def convert_minutes(total_minutes):
    hrs = total_minutes // 60
    mins = total_minutes % 60
    return f"{hrs} hrs {mins} minutes"
total_min=int(input())
print(convert_minutes(total_min))

