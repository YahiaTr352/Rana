<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsToMany;
use Illuminate\Database\Eloquent\Relations\HasMany;

class FirebaseNotification extends Model
{
    use HasFactory;
    
    protected $guarded = ['id'];

    public function notificationUsers(): HasMany
    {
        return $this->hasMany(FirebaseNotificationUser::class, 'firebase_notification_id', 'id');
    }


    public function users(): BelongsToMany 
    {
        return $this->belongsToMany(User::class, 'firebase_notification_user')->using(FirebaseNotificationUser::class);
    }
}
